//! `GET /library/collections`, `GET /library/collections/{collection_id}` and
//! `GET /library/collections/{collection_id}/items`. Stub: serves the collections of the
//! contract fixture, and their items from the library stub.

use axum::extract::{Path, Query};
use axum::response::{IntoResponse, Response};
use axum::routing::get;
use axum::{Json, Router};
use serde::Deserialize;
use serde_json::Value;

use crate::fixtures;
use crate::routes::library::{all_items, invalid_parameter, not_found};
use crate::state::AppState;

pub fn routes() -> Router<AppState> {
    Router::new()
        .route("/library/collections", get(list_collections))
        .route("/library/collections/{collection_id}", get(get_collection))
        .route(
            "/library/collections/{collection_id}/items",
            get(list_items),
        )
}

#[derive(Deserialize)]
struct CollectionFilter {
    kind: Option<String>,
}

async fn list_collections(Query(filter): Query<CollectionFilter>) -> Json<Vec<Value>> {
    let mut collections = all_collections();
    if let Some(kind) = filter.kind {
        collections.retain(|collection| collection["kind"] == kind.as_str());
    }
    Json(collections)
}

async fn get_collection(Path(collection_id): Path<i64>) -> Response {
    match find_collection(collection_id) {
        Some(collection) => Json(collection).into_response(),
        None => not_found("No such collection"),
    }
}

#[derive(Deserialize)]
struct ItemFilter {
    season: Option<u32>,
}

async fn list_items(Path(collection_id): Path<i64>, Query(filter): Query<ItemFilter>) -> Response {
    let Some(collection) = find_collection(collection_id) else {
        return not_found("No such collection");
    };
    if filter.season.is_some() && collection["kind"] != "series" {
        return invalid_parameter("season only applies to a series");
    }
    if filter.season == Some(0) {
        return invalid_parameter("season must be at least 1");
    }

    let mut items: Vec<Value> = all_items()
        .into_iter()
        .filter(|item| item["collection_id"] == collection_id)
        .filter(|item| filter.season.is_none_or(|season| item["season"] == season))
        .collect();
    // Series by season, then number; albums and podcasts by number alone (season is 0).
    items.sort_by_key(|item| {
        (
            item["season"].as_u64().unwrap_or(0),
            item["number"].as_u64().unwrap_or(0),
        )
    });
    Json(items).into_response()
}

/// The embedded documents are checked by the tests, so none is skipped.
fn all_collections() -> Vec<Value> {
    serde_json::from_str(fixtures::COLLECTIONS).unwrap_or_default()
}

fn find_collection(collection_id: i64) -> Option<Value> {
    all_collections()
        .into_iter()
        .find(|collection| collection["id"] == collection_id)
}
