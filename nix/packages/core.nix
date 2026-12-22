{
  lib,
  rustPlatform,
  sqlite,
}: let
  cargo-toml = lib.importTOML ../../core/Cargo.toml;
in
  rustPlatform.buildRustPackage (finalAttrs: {
    pname = "copycast-daemon";
    version = (cargo-toml.package or cargo-toml.workspace.package).version;

    src = lib.fileset.toSource {
      root = ../..;
      fileset = lib.fileset.unions [
        ../../core/Cargo.lock
        ../../core/Cargo.toml

        ../../core/migrations

        ../../core/crates/api/src
        ../../core/crates/api/Cargo.toml

        ../../core/crates/daemon/src
        ../../core/crates/daemon/Cargo.toml

        ../../contracts/fixtures
      ];
    };
    sourceRoot = "${finalAttrs.src.name}/core";

    buildInputs = [
      sqlite
    ];

    cargoLock.lockFile = finalAttrs.src + "/core/Cargo.lock";
  })
