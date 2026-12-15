//! `GET /library/collections`, `GET /library/collections/{collection_id}` and
//! `GET /library/collections/{collection_id}/items`, read from the library database.

use axum::extract::{Path, Query, State};
use axum::response::{IntoResponse, Response};
use axum::routing::get;
use axum::{Json, Router};
use serde::{Deserialize, Serialize};
use sqlx::{FromRow, SqlitePool};

use crate::routes::library::{collection_items, invalid_parameter, library_unreadable, not_found};
use crate::state::AppState;

/// A series, an album or a podcast, as the contract describes it.
#[derive(Debug, Serialize, FromRow)]
struct Collection {
    id: i64,
    kind: String,
    title: String,
    subtitle: Option<String>,
    year: Option<i64>,
    /// Always null for now: no route serves the posters yet.
    poster_url: Option<String>,
    /// Series only, counted from the episodes present.
    season_count: Option<i64>,
    item_count: i64,
}

macro_rules! select_collections {
    ($rest:literal) => {
        concat!(
            "SELECT id, kind, title, subtitle, year, NULL AS poster_url, \
             CASE WHEN kind = 'series' THEN (SELECT NULLIF(COUNT(DISTINCT season), 0) \
              FROM media_items WHERE collection_id = collections.id) END AS season_count, \
             (SELECT COUNT(*) FROM media_items WHERE collection_id = collections.id) AS item_count \
             FROM collections ",
            $rest
        )
    };
}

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

async fn list_collections(
    State(state): State<AppState>,
    Query(filter): Query<CollectionFilter>,
) -> Response {
    let collections = sqlx::query_as::<_, Collection>(select_collections!(
        "WHERE (?1 IS NULL OR kind = ?1) ORDER BY id"
    ))
    .bind(filter.kind)
    .fetch_all(&state.db)
    .await;

    match collections {
        Ok(collections) => Json(collections).into_response(),
        Err(error) => library_unreadable(&error),
    }
}

async fn get_collection(State(state): State<AppState>, Path(collection_id): Path<i64>) -> Response {
    match find_collection(&state.db, collection_id).await {
        Ok(Some(collection)) => Json(collection).into_response(),
        Ok(None) => not_found("No such collection"),
        Err(error) => library_unreadable(&error),
    }
}

#[derive(Deserialize)]
struct ItemFilter {
    season: Option<u32>,
}

async fn list_items(
    State(state): State<AppState>,
    Path(collection_id): Path<i64>,
    Query(filter): Query<ItemFilter>,
) -> Response {
    let collection = match find_collection(&state.db, collection_id).await {
        Ok(Some(collection)) => collection,
        Ok(None) => return not_found("No such collection"),
        Err(error) => return library_unreadable(&error),
    };
    if filter.season.is_some() && collection.kind != "series" {
        return invalid_parameter("season only applies to a series");
    }
    if filter.season == Some(0) {
        return invalid_parameter("season must be at least 1");
    }

    match collection_items(&state.db, collection_id, filter.season).await {
        Ok(items) => Json(items).into_response(),
        Err(error) => library_unreadable(&error),
    }
}

async fn find_collection(
    db: &SqlitePool,
    collection_id: i64,
) -> Result<Option<Collection>, sqlx::Error> {
    sqlx::query_as(select_collections!("WHERE id = ?"))
        .bind(collection_id)
        .fetch_optional(db)
        .await
}
