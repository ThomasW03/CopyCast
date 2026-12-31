//! `GET /library/items/{item_id}/stream`: the media file of an item, read by byte ranges.
//!
//! The file is found from the library database. A local source holds a directory, and the
//! item's path is relative to it (or absolute). Other kinds of source cannot be streamed yet.

use std::io::{self, SeekFrom};
use std::path::{Path as FsPath, PathBuf};

use axum::Router;
use axum::body::{Body, Bytes};
use axum::extract::{Path, State};
use axum::http::{HeaderMap, StatusCode, header};
use axum::response::{IntoResponse, Response};
use axum::routing::get;
use futures_util::stream;
use tokio::fs::File;
use tokio::io::{AsyncReadExt, AsyncSeekExt};

use crate::routes::library::{error_response, not_found};
use crate::state::AppState;

/// Largest piece read from the disk and sent in one go.
const CHUNK_SIZE: u64 = 64 * 1024;

pub fn routes() -> Router<AppState> {
    Router::new().route("/library/items/{item_id}/stream", get(stream_item))
}

async fn stream_item(
    State(state): State<AppState>,
    Path(item_id): Path<i64>,
    headers: HeaderMap,
) -> Response {
    let location = match media_location(&state, item_id).await {
        Ok(Some(location)) => location,
        Ok(None) => return not_found("No such media item, or its source cannot be streamed"),
        Err(error) => {
            tracing::error!(%error, item_id, "could not read the media location");
            return error_response(
                StatusCode::INTERNAL_SERVER_ERROR,
                "internal",
                "The library could not be read",
            );
        }
    };

    let mut file = match File::open(&location).await {
        Ok(file) => file,
        Err(error) if error.kind() == io::ErrorKind::NotFound => {
            return not_found("The media file is missing");
        }
        Err(error) => {
            tracing::error!(%error, item_id, "could not open the media file");
            return error_response(
                StatusCode::INTERNAL_SERVER_ERROR,
                "internal",
                "The media file could not be opened",
            );
        }
    };

    let length = match file.metadata().await {
        Ok(metadata) if metadata.is_file() => metadata.len(),
        _ => return not_found("The media file is missing"),
    };

    let (status, start, sent, content_range) = match requested_range(&headers, length) {
        Ok(None) => (StatusCode::OK, 0, length, None),
        Ok(Some((start, end))) => {
            let content_range = format!("bytes {start}-{end}/{length}");
            (
                StatusCode::PARTIAL_CONTENT,
                start,
                end - start + 1,
                Some(content_range),
            )
        }
        Err(()) => {
            return (
                StatusCode::RANGE_NOT_SATISFIABLE,
                [(header::CONTENT_RANGE, format!("bytes */{length}"))],
            )
                .into_response();
        }
    };

    if let Err(error) = file.seek(SeekFrom::Start(start)).await {
        tracing::error!(%error, item_id, "could not seek in the media file");
        return error_response(
            StatusCode::INTERNAL_SERVER_ERROR,
            "internal",
            "The media file could not be read",
        );
    }

    let mut response = Response::builder()
        .status(status)
        .header(header::CONTENT_TYPE, content_type(&location))
        .header(header::CONTENT_LENGTH, sent)
        .header(header::ACCEPT_RANGES, "bytes");
    if let Some(content_range) = content_range {
        response = response.header(header::CONTENT_RANGE, content_range);
    }
    response
        .body(file_body(file, sent))
        .unwrap_or_else(|_| StatusCode::INTERNAL_SERVER_ERROR.into_response())
}

/// The absolute path of an item's file, or `None` when the item does not exist or its source
/// is not a local directory.
async fn media_location(state: &AppState, item_id: i64) -> Result<Option<PathBuf>, sqlx::Error> {
    let row: Option<(String, String, String)> = sqlx::query_as(
        "SELECT sources.kind, sources.uri, media_items.path \
            FROM media_items JOIN sources ON sources.id = media_items.source_id \
            WHERE media_items.id = ?",
    )
    .bind(item_id)
    .fetch_optional(&state.db)
    .await?;

    Ok(row.and_then(|(kind, uri, path)| (kind == "local").then(|| FsPath::new(&uri).join(path))))
}

/// The inclusive byte range asked for, resolved against the length of the file.
///
/// `Ok(None)` when there is no `Range` header, so the whole file is sent. `Err(())` when the
/// header asks for something the file cannot give: several ranges, a malformed value, or a
/// start past the end.
fn requested_range(headers: &HeaderMap, length: u64) -> Result<Option<(u64, u64)>, ()> {
    let Some(value) = headers.get(header::RANGE) else {
        return Ok(None);
    };
    let spec = value
        .to_str()
        .map_err(|_| ())?
        .strip_prefix("bytes=")
        .ok_or(())?;
    if spec.contains(',') || length == 0 {
        return Err(());
    }
    let (first, last) = spec.split_once('-').ok_or(())?;
    let last_byte = length - 1;

    if first.is_empty() {
        // `bytes=-500`: the last 500 bytes.
        let suffix: u64 = last.parse().map_err(|_| ())?;
        if suffix == 0 {
            return Err(());
        }
        return Ok(Some((length.saturating_sub(suffix), last_byte)));
    }

    let start: u64 = first.parse().map_err(|_| ())?;
    if start > last_byte {
        return Err(());
    }
    let end = if last.is_empty() {
        last_byte
    } else {
        let end: u64 = last.parse().map_err(|_| ())?;
        if end < start {
            return Err(());
        }
        end.min(last_byte)
    };
    Ok(Some((start, end)))
}

/// The body of a response: the next `remaining` bytes of the file, read in chunks.
fn file_body(file: File, remaining: u64) -> Body {
    Body::from_stream(stream::try_unfold((file, remaining), next_chunk))
}

async fn next_chunk(
    (mut file, remaining): (File, u64),
) -> io::Result<Option<(Bytes, (File, u64))>> {
    if remaining == 0 {
        return Ok(None);
    }
    let mut chunk = vec![0u8; remaining.min(CHUNK_SIZE) as usize];
    let read = file.read(&mut chunk).await?;
    if read == 0 {
        // The file got shorter after it was measured: end the body here.
        return Ok(None);
    }
    chunk.truncate(read);
    Ok(Some((Bytes::from(chunk), (file, remaining - read as u64))))
}

/// The media type, from the extension. Players sniff the content, so an unknown extension is
/// sent as a plain binary stream.
fn content_type(path: &FsPath) -> &'static str {
    let extension = path
        .extension()
        .and_then(|extension| extension.to_str())
        .unwrap_or_default()
        .to_ascii_lowercase();
    match extension.as_str() {
        "mp4" | "m4v" => "video/mp4",
        "mov" => "video/quicktime",
        "mkv" => "video/x-matroska",
        "webm" => "video/webm",
        "m4a" => "audio/mp4",
        "mp3" => "audio/mpeg",
        "flac" => "audio/flac",
        "ogg" | "oga" | "opus" => "audio/ogg",
        "wav" => "audio/wav",
        _ => "application/octet-stream",
    }
}
