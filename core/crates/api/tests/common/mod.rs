//! Helpers shared by the integration tests.
//!
//! Each test file compiles this module on its own, so helpers it does not use are expected.
#![allow(dead_code)]

use std::net::SocketAddr;

use axum::body::Body;
use axum::http::{Method, Request, StatusCode};
use copycast_api::{AppState, EventBus, router};
use http_body_util::BodyExt;
use serde_json::Value;
use sqlx::SqlitePool;
use sqlx::sqlite::SqlitePoolOptions;
use tokio::net::TcpListener;
use tower::ServiceExt;

const LIBRARY_ITEMS: &str = include_str!("../../../../../contracts/fixtures/library-items.json");
const COLLECTIONS: &str = include_str!("../../../../../contracts/fixtures/collections.json");
const COLLECTION_ITEMS: &str =
    include_str!("../../../../../contracts/fixtures/collection-items.json");
const DEMO_ITEMS: &str = include_str!("demo_items.json");

/// An application with a migrated in-memory database, seeded with the contract fixtures.
pub async fn test_state() -> AppState {
    // One connection, so that every query sees the same in-memory database.
    let db = SqlitePoolOptions::new()
        .max_connections(1)
        .connect("sqlite::memory:")
        .await
        .expect("in-memory database opens");
    sqlx::migrate!("../../migrations")
        .run(&db)
        .await
        .expect("migrations apply");
    seed(&db).await;
    AppState::new(db, EventBus::new())
}

async fn seed(db: &SqlitePool) {
    sqlx::query("INSERT INTO sources (id, kind, name, uri) VALUES (1, 'local', 'Test', '.')")
        .execute(db)
        .await
        .unwrap();
    sqlx::query("INSERT INTO profiles (id, name) VALUES (1, 'Alex')")
        .execute(db)
        .await
        .unwrap();

    for collection in rows(COLLECTIONS) {
        sqlx::query(
            "INSERT INTO collections (id, kind, title, subtitle, year) VALUES (?, ?, ?, ?, ?)",
        )
        .bind(collection["id"].as_i64())
        .bind(collection["kind"].as_str())
        .bind(collection["title"].as_str())
        .bind(collection["subtitle"].as_str())
        .bind(collection["year"].as_i64())
        .execute(db)
        .await
        .unwrap();
    }

    for document in [LIBRARY_ITEMS, COLLECTION_ITEMS, DEMO_ITEMS] {
        for item in rows(document) {
            seed_item(db, &item).await;
        }
    }
}

async fn seed_item(db: &SqlitePool, item: &Value) {
    let id = item["id"].as_i64();
    sqlx::query(
        "INSERT INTO media_items (id, source_id, kind, title, year, duration_ms, path, \
            added_at, collection_id, season, number, artist) \
            VALUES (?, 1, ?, ?, ?, ?, ?, COALESCE(?, '2000-01-01T00:00:00Z'), ?, ?, ?, ?)",
    )
    .bind(id)
    .bind(item["kind"].as_str())
    .bind(item["title"].as_str())
    .bind(item["year"].as_i64())
    .bind(item["duration_ms"].as_i64())
    .bind(format!("item-{}", item["id"]))
    .bind(item["added_at"].as_str())
    .bind(item["collection_id"].as_i64())
    .bind(item["season"].as_i64())
    .bind(item["number"].as_i64())
    .bind(item["artist"].as_str())
    .execute(db)
    .await
    .unwrap();

    if let Some(position) = item["resume_position_ms"].as_i64() {
        sqlx::query(
            "INSERT INTO playback_progress (profile_id, media_id, position_ms) VALUES (1, ?, ?)",
        )
        .bind(id)
        .bind(position)
        .execute(db)
        .await
        .unwrap();
    }
}

fn rows(document: &str) -> Vec<Value> {
    serde_json::from_str(document).expect("fixture is a JSON array")
}

pub async fn get_json(state: AppState, uri: &str) -> (StatusCode, Value) {
    let request = Request::get(uri).body(Body::empty()).unwrap();
    call(state, request).await
}

pub async fn post_json(state: AppState, uri: &str, body: Value) -> (StatusCode, Value) {
    let request = Request::builder()
        .method(Method::POST)
        .uri(uri)
        .header("content-type", "application/json")
        .body(Body::from(body.to_string()))
        .unwrap();
    call(state, request).await
}

/// Starts the API on a free local port and returns its address.
pub async fn spawn_server(state: AppState) -> SocketAddr {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    tokio::spawn(async move {
        axum::serve(listener, router(state)).await.unwrap();
    });
    address
}

async fn call(state: AppState, request: Request<Body>) -> (StatusCode, Value) {
    let response = router(state).oneshot(request).await.unwrap();
    let status = response.status();
    let bytes = response.into_body().collect().await.unwrap().to_bytes();
    (status, parse_body(&bytes))
}

/// An empty body (for example `202 Accepted`) is reported as JSON `null`.
fn parse_body(bytes: &[u8]) -> Value {
    if bytes.is_empty() {
        return Value::Null;
    }
    serde_json::from_slice(bytes).unwrap_or(Value::Null)
}
