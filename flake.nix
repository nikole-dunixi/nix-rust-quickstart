{
  description = "Quickstart for Rust with Nix";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.systems.url = "github:nix-systems/default";
  inputs.flake-utils = {
    url = "github:numtide/flake-utils";
    inputs.systems.follows = "systems";
  };
  inputs.rust-overlay = {
    url = "github:oxalica/rust-overlay";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, flake-utils, rust-overlay, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };
        rustToolchain = pkgs.rust-bin.selectLatestNightlyWith (toolchain: toolchain.default.override {
          extensions = [
            "cargo"
            "clippy"
            "llvm-tools"
            "rustc"
            "rustfmt"
            "rust-src"
            "rust-analyzer"
          ];
          targets = [
            "arm-unknown-linux-gnueabihf"
            "wasm32-wasip2"
            "wasm32-unknown-unknown"
          ];
        });
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.cargo-watch
            pkgs.openssl
            pkgs.wasm-pack
            pkgs.wasm-bindgen-cli
            rustToolchain
          ];

          shellHook = ''
            echo "----"
            echo "rust-analyzer $(rust-analyzer --version)"
            echo "----"
          '';
        };
      }
    );
}
