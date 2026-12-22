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
            # Generated, never edited by hand: the Windows and Linux runners
            # that `flutter create` writes.
            excludes = ["flake.lock" "^app/(windows|linux)/"];
          };

          commitizen.enable = true;

          # nix formatter
          alejandra.enable = true;
        };
      };
    });

    packages = forAllSystems (system:
      nixpkgs.lib.packagesFromDirectoryRecursive {
        inherit (nixpkgs.legacyPackages.${system}) callPackage;
        directory = ./nix/packages;
      });

    devShells = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      pre-commit = self.checks.${system}.pre-commit-check;
    in {
      default = pkgs.mkShell {
        inherit (pre-commit) shellHook;
        buildInputs = pre-commit.enabledPackages;
      };
      rust = pkgs.mkShell {
        inherit (pre-commit) shellHook;
        buildInputs =
          pre-commit.enabledPackages
          ++ [
            pkgs.cargo
          ];
      };
    });
  };
}
