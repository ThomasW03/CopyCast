# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Initial repository setup: license, contribution guidelines, issue and pull request templates, architecture decision records.
- Control API contracts (OpenAPI, WebSocket events, extension manifest) and example payloads.
- Daemon skeleton in Rust: health route, event WebSocket, stub library, playback, queue and pairing routes, SQLite schema, network announcement.
- Remote app for Android and iOS in Flutter: finds the daemon on the network or by address, pairs with the on-screen code, controls playback and volume, and plays media from the library. English and French.
