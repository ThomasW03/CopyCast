{
  mkShell,
  # dev tools
  pre-commit, # alternative to pre-commit
  # toolchain
  rustc,
  cargo,
  clippy,
  cargo-tarpaulin,
  cargo-expand,
  rustfmt,
}:
mkShell {
  name = "R-SNES dev shell";
  shellHook = ''
    pre-commit install
  '';

  nativeBuildInputs = [
    pre-commit

    rustc
    cargo
    clippy
    cargo-tarpaulin
    cargo-expand
    rustfmt
  ];
}
