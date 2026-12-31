{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    ...
  } @ inputs: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "aarch64-linux"
      "aarch64-darwin"
      "x86_64-linux"
    ];
  in {
    checks = forAllSystems (system: {
      pre-commit-check = inputs.git-hooks.lib.${system}.run {
        src = ./.;
        hooks = {
          trim-trailing-whitespace.enable = true;
          end-of-file-fixer.enable = true;
          mixed-line-endings = {
            enable = true;
            args = ["--fix=lf"];
          };
          check-yaml.enable = true;
          check-json.enable = true;
          check-merge-conflicts.enable = true;
          check-added-large-files = {
            enable = true;
            args = ["--maxkb=500"];
          };
          detect-private-keys.enable = true;

          markdownlint.enable = true;

          editorconfig-checker = {
            enable = true;
            # Generated, never edited by hand: the platform projects that
            # `flutter create` writes for the living-room and remote apps.
            excludes = ["flake.lock" "^app/(windows|linux)/" "^mobile/(android|ios)/"];
          };

          commitizen.enable = true;

          # nix formatter
          alejandra.enable = true;
        };
      };
    });
    # packages = forAllSystems (system: {
    #   default = nixpkgs.legacyPackages.${system}.callPackage ./nix/package.nix {};
    # });

    devShells = forAllSystems (system: {
      default = let
        pkgs = nixpkgs.legacyPackages.${system};
        inherit (self.checks.${system}.pre-commit-check) shellHook enabledPackages;
      in
        pkgs.mkShell {
          inherit shellHook;
          buildInputs =
            enabledPackages
            ++ [
            ];
        };
    });
  };
}
