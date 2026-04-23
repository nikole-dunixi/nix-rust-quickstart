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
  inputs.rusttoolchain-toml = {
    url = "path:./rust-toolchain.toml";
    flake = false;
  };

  outputs =
    { nixpkgs, flake-utils, rust-overlay, rusttoolchain-toml, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };
        rustToolchain = pkgs.rust-bin.fromRustupToolchainFile rusttoolchain-toml;
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.cargo-watch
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
