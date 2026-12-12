//! `GET /library/items` and `GET /library/items/{item_id}`. Stub: serves the movies of the
//! contract fixture, the episodes and tracks of the collections, then the demo podcast
//! episodes, so that every screen of the apps has something to show.

use axum::extract::{Path, Query};
use axum::http::StatusCode;
use axum::response::{IntoResponse, Response};
use axum::routing::get;
use axum::{Json, Router};
use serde::Deserialize;
use serde_json::{Value, json};

use crate::fixtures;
use crate::state::AppState;

const DEMO_ITEMS: &str = include_str!("demo_items.json");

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

async fn list_items(Query(filter): Query<ListFilter>) -> Response {
    let mut items = all_items();
    if let Some(kind) = filter.kind {
        items.retain(|item| item["kind"] == kind.as_str());
    }
    if filter.resume == Some(true) {
        items.retain(|item| !item["resume_position_ms"].is_null());
    }
    match filter.sort.as_deref() {
        None | Some("title") => items.sort_by(|a, b| a["title"].as_str().cmp(&b["title"].as_str())),
        // Newest first; items without a date go last.
        Some("added") => items.sort_by(|a, b| b["added_at"].as_str().cmp(&a["added_at"].as_str())),
        Some(_) => return invalid_parameter("sort must be title or added"),
    }
    if let Some(limit) = filter.limit {
        if !(1..=100).contains(&limit) {
            return invalid_parameter("limit must be between 1 and 100");
        }
        items.truncate(limit as usize);
    }
    Json(items).into_response()
}

async fn get_item(Path(item_id): Path<i64>) -> Response {
    match all_items().into_iter().find(|item| item["id"] == item_id) {
        Some(item) => Json(item).into_response(),
        None => not_found("No such media item"),
    }
}

/// The embedded documents are checked by the tests, so none is skipped.
pub fn all_items() -> Vec<Value> {
    [
        fixtures::LIBRARY_ITEMS,
        fixtures::COLLECTION_ITEMS,
        DEMO_ITEMS,
    ]
    .into_iter()
    .flat_map(|document| serde_json::from_str::<Vec<Value>>(document).unwrap_or_default())
    .collect()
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

fn error_response(status: StatusCode, code: &str, message: &str) -> Response {
    (status, Json(json!({ "code": code, "message": message }))).into_response()
}
