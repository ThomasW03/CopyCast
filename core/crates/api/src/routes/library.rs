//! `GET /library/items` and `GET /library/items/{item_id}`, read from the library database.

use axum::extract::{Path, Query, State};
use axum::http::StatusCode;
use axum::response::{IntoResponse, Response};
use axum::routing::get;
use axum::{Json, Router};
use serde::{Deserialize, Serialize};
use serde_json::json;
use sqlx::{FromRow, SqlitePool};

use crate::state::AppState;

/// A media item as the contract describes it.
#[derive(Debug, Serialize, FromRow)]
pub struct MediaItem {
    id: i64,
    kind: String,
    title: String,
    year: Option<i64>,
    duration_ms: i64,
    /// Always null for now: no route serves the posters yet.
    poster_url: Option<String>,
    collection_id: Option<i64>,
    season: Option<i64>,
    number: Option<i64>,
    artist: Option<String>,
    resume_position_ms: Option<i64>,
    added_at: Option<String>,
}

/// Every column of [`MediaItem`]. The resume position is the latest one saved and not watched.
macro_rules! select_items {
    ($rest:literal) => {
        concat!(
            "SELECT * FROM (SELECT id, kind, title, year, duration_ms, NULL AS poster_url, \
             collection_id, season, number, artist, \
             (SELECT position_ms FROM playback_progress \
              WHERE media_id = media_items.id AND watched = 0 AND position_ms > 0 \
              ORDER BY updated_at DESC LIMIT 1) AS resume_position_ms, \
             strftime('%Y-%m-%dT%H:%M:%SZ', added_at) AS added_at \
             FROM media_items) ",
            $rest
        )
    };
}

pub fn routes() -> Router<AppState> {
    Router::new()
        .route("/library/items", get(list_items))
        .route("/library/items/{item_id}", get(get_item))
}

#[derive(Deserialize)]
struct ListFilter {
    kind: Option<String>,
    resume: Option<bool>,
    sort: Option<String>,
    limit: Option<u32>,
}

async fn list_items(State(state): State<AppState>, Query(filter): Query<ListFilter>) -> Response {
    let newest_first = match filter.sort.as_deref() {
        None | Some("title") => false,
        Some("added") => true,
        Some(_) => return invalid_parameter("sort must be title or added"),
    };
    if filter
        .limit
        .is_some_and(|limit| !(1..=100).contains(&limit))
    {
        return invalid_parameter("limit must be between 1 and 100");
    }

    // Items without a date go last when the newest come first. A negative limit means no limit.
    let items = sqlx::query_as::<_, MediaItem>(select_items!(
        "WHERE (?1 IS NULL OR kind = ?1) AND (?2 = 0 OR resume_position_ms IS NOT NULL) \
         ORDER BY CASE WHEN ?3 THEN added_at END DESC, title, id LIMIT ?4"
    ))
    .bind(filter.kind)
    .bind(filter.resume == Some(true))
    .bind(newest_first)
    .bind(filter.limit.map_or(-1, i64::from))
    .fetch_all(&state.db)
    .await;

    match items {
        Ok(items) => Json(items).into_response(),
        Err(error) => library_unreadable(&error),
    }
}

async fn get_item(State(state): State<AppState>, Path(item_id): Path<i64>) -> Response {
    match find_item(&state.db, item_id).await {
        Ok(Some(item)) => Json(item).into_response(),
        Ok(None) => not_found("No such media item"),
        Err(error) => library_unreadable(&error),
    }
}

async fn find_item(db: &SqlitePool, item_id: i64) -> Result<Option<MediaItem>, sqlx::Error> {
    sqlx::query_as(select_items!("WHERE id = ?"))
        .bind(item_id)
        .fetch_optional(db)
        .await
}

/// The items of a collection: series by season then number, albums and podcasts by number.
pub async fn collection_items(
    db: &SqlitePool,
    collection_id: i64,
    season: Option<u32>,
) -> Result<Vec<MediaItem>, sqlx::Error> {
    sqlx::query_as(select_items!(
        "WHERE collection_id = ?1 AND (?2 IS NULL OR season = ?2) ORDER BY season, number, id"
    ))
    .bind(collection_id)
    .bind(season)
    .fetch_all(db)
    .await
}

/// A `500` with the contract's error body. The cause is logged, not sent.
pub fn library_unreadable(error: &sqlx::Error) -> Response {
    tracing::error!(%error, "could not read the library");
    error_response(
        StatusCode::INTERNAL_SERVER_ERROR,
        "internal",
        "The library could not be read",
    )
}

/// A `404` with the contract's error body.
pub fn not_found(message: &str) -> Response {
    error_response(StatusCode::NOT_FOUND, "not_found", message)
}

/// A `422` with the contract's error body, for a query parameter out of range.
pub fn invalid_parameter(message: &str) -> Response {
    error_response(
        StatusCode::UNPROCESSABLE_ENTITY,
        "invalid_parameter",
        message,
    )
}

/// Any error, with the contract's error body.
pub fn error_response(status: StatusCode, code: &str, message: &str) -> Response {
    (status, Json(json!({ "code": code, "message": message }))).into_response()
}
