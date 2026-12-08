//! `GET /library/items` and `GET /library/items/{item_id}`. Stub: serves the movies of the
//! contract fixture, then a few episodes, tracks and podcast episodes so that every screen of
//! the apps has something to show.

use axum::extract::{Path, Query};
use axum::http::StatusCode;
use axum::response::IntoResponse;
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
}

async fn list_items(Query(filter): Query<ListFilter>) -> Json<Vec<Value>> {
    let mut items = all_items();
    if let Some(kind) = filter.kind {
        items.retain(|item| item["kind"] == kind.as_str());
    }
    Json(items)
}

async fn get_item(Path(item_id): Path<i64>) -> impl IntoResponse {
    match all_items().into_iter().find(|item| item["id"] == item_id) {
        Some(item) => Json(item).into_response(),
        None => {
            let error = json!({ "code": "not_found", "message": "No such media item" });
            (StatusCode::NOT_FOUND, Json(error)).into_response()
        }
    }
}

/// The embedded documents are checked by the tests, so none is skipped.
fn all_items() -> Vec<Value> {
    [fixtures::LIBRARY_ITEMS, DEMO_ITEMS]
        .into_iter()
        .flat_map(|document| serde_json::from_str::<Vec<Value>>(document).unwrap_or_default())
        .collect()
}
