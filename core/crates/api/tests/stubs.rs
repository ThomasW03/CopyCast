//! The library routes read the database, seeded with the contract fixtures. The other routes
//! are stubs that serve `contracts/fixtures/` until the real logic exists.

mod common;

use axum::http::StatusCode;
use common::{get_json, post_json, test_state};
use copycast_api::Event;
use serde_json::json;

#[tokio::test]
async fn library_items_are_served_from_the_database() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/items").await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body.as_array().unwrap().len(), 9);
    assert_eq!(body[0]["title"], "Big Buck Bunny");
}

#[tokio::test]
async fn library_items_are_filtered_by_kind() {
    for kind in ["movie", "episode", "track", "podcast_episode"] {
        let uri = format!("/api/v1/library/items?kind={kind}");

        let (status, body) = get_json(test_state().await, &uri).await;

        assert_eq!(status, StatusCode::OK);
        let items = body.as_array().unwrap();
        assert!(!items.is_empty());
        assert!(items.iter().all(|item| item["kind"] == kind));
    }
}

#[tokio::test]
async fn a_single_library_item_is_served() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/items/6").await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["id"], 6);
}

#[tokio::test]
async fn an_unknown_library_item_is_not_found() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/items/999").await;

    assert_eq!(status, StatusCode::NOT_FOUND);
    assert_eq!(body["code"], "not_found");
}

#[tokio::test]
async fn playback_state_is_served() {
    let (status, body) = get_json(test_state().await, "/api/v1/playback").await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["status"], "playing");
}

#[tokio::test]
async fn queue_is_served() {
    let (status, body) = get_json(test_state().await, "/api/v1/queue").await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body.as_array().unwrap().len(), 2);
}

#[tokio::test]
async fn a_valid_playback_command_is_accepted() {
    let command = json!({ "action": "seek", "position_ms": 5000 });

    let (status, _) = post_json(test_state().await, "/api/v1/playback/commands", command).await;

    assert_eq!(status, StatusCode::ACCEPTED);
}

#[tokio::test]
async fn an_unknown_playback_command_is_rejected() {
    let command = json!({ "action": "explode" });

    let (status, _) = post_json(test_state().await, "/api/v1/playback/commands", command).await;

    assert_eq!(status, StatusCode::UNPROCESSABLE_ENTITY);
}

#[tokio::test]
async fn a_pairing_request_announces_the_code_to_the_screen() {
    let state = test_state().await;
    let mut events = state.events.subscribe();

    let (status, body) = post_json(
        state,
        "/api/v1/pairing/requests",
        json!({ "device_name": "Pixel 8" }),
    )
    .await;

    assert_eq!(status, StatusCode::CREATED);
    assert_eq!(body["request_id"], "req_demo");
    let Event::PairingRequested { device_name, .. } = events.recv().await.unwrap() else {
        panic!("expected a pairing.requested event");
    };
    assert_eq!(device_name, "Pixel 8");
}

#[tokio::test]
async fn confirming_a_pairing_request_returns_a_token() {
    let (status, body) = post_json(
        test_state().await,
        "/api/v1/pairing/requests/req_demo/confirm",
        json!({ "code": "482913" }),
    )
    .await;

    assert_eq!(status, StatusCode::OK);
    assert!(body["token"].is_string());
}

#[tokio::test]
async fn collections_are_served_from_the_database() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/collections").await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body.as_array().unwrap().len(), 3);
}

#[tokio::test]
async fn collections_are_filtered_by_kind() {
    let (status, body) =
        get_json(test_state().await, "/api/v1/library/collections?kind=album").await;

    assert_eq!(status, StatusCode::OK);
    let collections = body.as_array().unwrap();
    assert_eq!(collections.len(), 1);
    assert_eq!(collections[0]["title"], "Lignes de côte");
}

#[tokio::test]
async fn a_single_collection_is_served() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/collections/10").await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["title"], "Les Guetteurs");
    assert_eq!(body["season_count"], 1);
    assert_eq!(body["item_count"], 2);
}

#[tokio::test]
async fn an_unknown_collection_is_not_found() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/collections/999").await;

    assert_eq!(status, StatusCode::NOT_FOUND);
    assert_eq!(body["code"], "not_found");
}

#[tokio::test]
async fn series_items_are_ordered_by_season_then_number() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/collections/10/items").await;

    assert_eq!(status, StatusCode::OK);
    let ids: Vec<_> = body
        .as_array()
        .unwrap()
        .iter()
        .map(|item| item["id"].clone())
        .collect();
    assert_eq!(ids, [json!(4), json!(5)]);
}

#[tokio::test]
async fn series_items_are_filtered_by_season() {
    let (_, season_one) = get_json(
        test_state().await,
        "/api/v1/library/collections/10/items?season=1",
    )
    .await;
    let (status, season_two) = get_json(
        test_state().await,
        "/api/v1/library/collections/10/items?season=2",
    )
    .await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(season_one.as_array().unwrap().len(), 2);
    assert!(season_two.as_array().unwrap().is_empty());
}

#[tokio::test]
async fn album_items_are_ordered_by_track_number() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/collections/11/items").await;

    assert_eq!(status, StatusCode::OK);
    let ids: Vec<_> = body
        .as_array()
        .unwrap()
        .iter()
        .map(|item| item["id"].clone())
        .collect();
    assert_eq!(ids, [json!(6), json!(7)]);
}

#[tokio::test]
async fn a_season_filter_on_an_album_is_rejected() {
    let (status, body) = get_json(
        test_state().await,
        "/api/v1/library/collections/11/items?season=1",
    )
    .await;

    assert_eq!(status, StatusCode::UNPROCESSABLE_ENTITY);
    assert_eq!(body["code"], "invalid_parameter");
}

#[tokio::test]
async fn season_zero_is_rejected() {
    let (status, _) = get_json(
        test_state().await,
        "/api/v1/library/collections/10/items?season=0",
    )
    .await;

    assert_eq!(status, StatusCode::UNPROCESSABLE_ENTITY);
}

#[tokio::test]
async fn items_of_an_unknown_collection_are_not_found() {
    let (status, body) =
        get_json(test_state().await, "/api/v1/library/collections/999/items").await;

    assert_eq!(status, StatusCode::NOT_FOUND);
    assert_eq!(body["code"], "not_found");
}

#[tokio::test]
async fn the_resume_shelf_lists_only_started_items() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/items?resume=true").await;

    assert_eq!(status, StatusCode::OK);
    let ids: Vec<_> = body
        .as_array()
        .unwrap()
        .iter()
        .map(|item| item["id"].clone())
        .collect();
    assert_eq!(ids, [json!(5)]);
}

#[tokio::test]
async fn the_added_shelf_is_newest_first_and_limited() {
    let (status, body) = get_json(
        test_state().await,
        "/api/v1/library/items?sort=added&limit=3",
    )
    .await;

    assert_eq!(status, StatusCode::OK);
    let ids: Vec<_> = body
        .as_array()
        .unwrap()
        .iter()
        .map(|item| item["id"].clone())
        .collect();
    assert_eq!(ids, [json!(9), json!(7), json!(6)]);
}

#[tokio::test]
async fn an_out_of_range_limit_is_rejected() {
    for limit in [0, 101] {
        let uri = format!("/api/v1/library/items?limit={limit}");

        let (status, _) = get_json(test_state().await, &uri).await;

        assert_eq!(status, StatusCode::UNPROCESSABLE_ENTITY);
    }
}

#[tokio::test]
async fn an_unknown_sort_is_rejected() {
    let (status, _) = get_json(test_state().await, "/api/v1/library/items?sort=bogus").await;

    assert_eq!(status, StatusCode::UNPROCESSABLE_ENTITY);
}

#[tokio::test]
async fn the_library_is_sorted_by_title_by_default() {
    let (_, body) = get_json(test_state().await, "/api/v1/library/items").await;

    let titles: Vec<_> = body
        .as_array()
        .unwrap()
        .iter()
        .map(|item| item["title"].clone())
        .collect();
    let mut sorted = titles.clone();
    sorted.sort_by(|a, b| a.as_str().cmp(&b.as_str()));
    assert_eq!(titles, sorted);
}

#[tokio::test]
async fn an_unknown_kind_gives_an_empty_list() {
    let (status, body) = get_json(test_state().await, "/api/v1/library/items?kind=bogus").await;

    assert_eq!(status, StatusCode::OK);
    assert!(body.as_array().unwrap().is_empty());
}

#[tokio::test]
async fn an_empty_library_gives_empty_lists() {
    let state = test_state().await;
    sqlx::query("DELETE FROM media_items")
        .execute(&state.db)
        .await
        .unwrap();

    let (status, body) = get_json(state, "/api/v1/library/items").await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body, json!([]));
}
