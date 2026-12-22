//! `GET /library/items/{id}/stream`, against a real file in a temporary folder.

use axum::body::Body;
use axum::http::{Request, StatusCode, header};
use copycast_api::{AppState, EventBus, router};
use http_body_util::BodyExt;
use sqlx::SqlitePool;
use sqlx::sqlite::SqlitePoolOptions;
use tempfile::TempDir;
use tower::ServiceExt;

/// The file of the test: ten bytes, so every range is easy to check.
const CONTENT: &[u8] = b"0123456789";

/// A migrated database with one local source holding `clip.mp4` (item 1), and one item of a
/// source that cannot be streamed yet (item 2).
async fn library() -> (AppState, TempDir) {
    let folder = tempfile::tempdir().unwrap();
    std::fs::write(folder.path().join("clip.mp4"), CONTENT).unwrap();

    // One connection, so that every query sees the same in-memory database.
    let db: SqlitePool = SqlitePoolOptions::new()
        .max_connections(1)
        .connect("sqlite::memory:")
        .await
        .unwrap();
    sqlx::migrate!("../../migrations").run(&db).await.unwrap();

    sqlx::query("INSERT INTO sources (id, kind, name, uri) VALUES (1, 'local', 'Test', ?)")
        .bind(folder.path().to_str().unwrap())
        .execute(&db)
        .await
        .unwrap();
    sqlx::query("INSERT INTO sources (id, kind, name, uri) VALUES (2, 'webdav', 'Remote', 'https://example.test/')")
        .execute(&db)
        .await
        .unwrap();
    for (id, source_id, path) in [
        (1, 1, "clip.mp4"),
        (2, 1, "missing.mp4"),
        (3, 2, "remote.mp4"),
    ] {
        sqlx::query(
            "INSERT INTO media_items (id, source_id, kind, title, path) VALUES (?, ?, 'movie', 'Clip', ?)",
        )
        .bind(id)
        .bind(source_id)
        .bind(path)
        .execute(&db)
        .await
        .unwrap();
    }

    (AppState::new(db, EventBus::new()), folder)
}

struct Reply {
    status: StatusCode,
    headers: axum::http::HeaderMap,
    body: Vec<u8>,
}

async fn get(state: AppState, uri: &str, range: Option<&str>) -> Reply {
    let mut request = Request::get(uri);
    if let Some(range) = range {
        request = request.header(header::RANGE, range);
    }
    let response = router(state)
        .oneshot(request.body(Body::empty()).unwrap())
        .await
        .unwrap();
    let status = response.status();
    let headers = response.headers().clone();
    let body = response
        .into_body()
        .collect()
        .await
        .unwrap()
        .to_bytes()
        .to_vec();
    Reply {
        status,
        headers,
        body,
    }
}

fn header_value(reply: &Reply, name: header::HeaderName) -> &str {
    reply.headers.get(name).unwrap().to_str().unwrap()
}

#[tokio::test]
async fn the_whole_file_is_served_without_a_range() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/1/stream", None).await;

    assert_eq!(reply.status, StatusCode::OK);
    assert_eq!(reply.body, CONTENT);
    assert_eq!(header_value(&reply, header::CONTENT_TYPE), "video/mp4");
    assert_eq!(header_value(&reply, header::CONTENT_LENGTH), "10");
    assert_eq!(header_value(&reply, header::ACCEPT_RANGES), "bytes");
}

#[tokio::test]
async fn a_closed_range_is_served_as_partial_content() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/1/stream", Some("bytes=2-5")).await;

    assert_eq!(reply.status, StatusCode::PARTIAL_CONTENT);
    assert_eq!(reply.body, b"2345");
    assert_eq!(header_value(&reply, header::CONTENT_RANGE), "bytes 2-5/10");
    assert_eq!(header_value(&reply, header::CONTENT_LENGTH), "4");
}

#[tokio::test]
async fn an_open_range_runs_to_the_end_of_the_file() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/1/stream", Some("bytes=7-")).await;

    assert_eq!(reply.status, StatusCode::PARTIAL_CONTENT);
    assert_eq!(reply.body, b"789");
    assert_eq!(header_value(&reply, header::CONTENT_RANGE), "bytes 7-9/10");
}

#[tokio::test]
async fn a_suffix_range_serves_the_last_bytes() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/1/stream", Some("bytes=-3")).await;

    assert_eq!(reply.status, StatusCode::PARTIAL_CONTENT);
    assert_eq!(reply.body, b"789");
    assert_eq!(header_value(&reply, header::CONTENT_RANGE), "bytes 7-9/10");
}

#[tokio::test]
async fn an_end_past_the_file_is_cut_to_its_last_byte() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/1/stream", Some("bytes=8-100")).await;

    assert_eq!(reply.status, StatusCode::PARTIAL_CONTENT);
    assert_eq!(reply.body, b"89");
    assert_eq!(header_value(&reply, header::CONTENT_RANGE), "bytes 8-9/10");
}

#[tokio::test]
async fn a_range_past_the_end_is_not_satisfiable() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/1/stream", Some("bytes=10-")).await;

    assert_eq!(reply.status, StatusCode::RANGE_NOT_SATISFIABLE);
    assert_eq!(header_value(&reply, header::CONTENT_RANGE), "bytes */10");
}

#[tokio::test]
async fn an_inverted_or_malformed_range_is_not_satisfiable() {
    for range in [
        "bytes=5-2",
        "bytes=abc-",
        "items=0-1",
        "bytes=0-1,3-4",
        "bytes=-0",
    ] {
        let (state, _folder) = library().await;

        let reply = get(state, "/api/v1/library/items/1/stream", Some(range)).await;

        assert_eq!(
            reply.status,
            StatusCode::RANGE_NOT_SATISFIABLE,
            "range {range}"
        );
    }
}

#[tokio::test]
async fn an_unknown_item_is_not_found() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/999/stream", None).await;

    assert_eq!(reply.status, StatusCode::NOT_FOUND);
}

#[tokio::test]
async fn a_file_missing_from_the_disk_is_not_found() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/2/stream", None).await;

    assert_eq!(reply.status, StatusCode::NOT_FOUND);
    let body: serde_json::Value = serde_json::from_slice(&reply.body).unwrap();
    assert_eq!(body["code"], "not_found");
}

#[tokio::test]
async fn a_source_that_cannot_be_streamed_yet_is_not_found() {
    let (state, _folder) = library().await;

    let reply = get(state, "/api/v1/library/items/3/stream", None).await;

    assert_eq!(reply.status, StatusCode::NOT_FOUND);
}
