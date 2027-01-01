{
  description = "Rust toolchains";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
        tests =
          builtins.map
            (
              case:
              let
                rust = import ./pkgs/rust {
                  inherit (pkgs)
                    rust
                    callPackage
                    lib
                    stdenv
                    fetchurl
                    ;
                  inherit (case.rust) version rustcHash rustSrcHash;
                };
                llvm = pkgs.callPackage ./pkgs/llvm.nix {
                  version = case.llvm.version;
                  hash = case.llvm.llvmHash;
                };
                libllvm = pkgs.callPackage ./pkgs/libllvm.nix {
                  version = case.llvm.version;
                  hash = case.llvm.libllvmHash;
                };
              in
              {
                name = "${case.rust.version}-${case.llvm.version}";
                value = pkgs.mkShell {
                  buildInputs = [
                    rust
                    llvm
                    libllvm
                  ];
                };
              }
            )
            [
              {
                rust = {
                  version = "1.89.0.0";
                  rustcHash = "sha256-tylP1bsGi+U+ByXHFwAycZGFkWy6G5tXUs/+mrq1hXA=";
                  rustSrcHash = "sha256-3Xo1U7fkmtJVWfGCh394Chbet+TBCMo7evxcFeUa7iM=";
                };

                llvm = {
                  version = "20.1.1_20250829";
                  llvmHash = "sha256-iJEMITUMBqUh8kMwTRo629t4RHEjs/jidJOqt148wH8=";
                  libllvmHash = "sha256-ASjiqGsmLj7fzgJgNO3gfi9FcysQxsuKxSLI9Mcr79g=";
                };
              }
              {
                rust = {
                  version = "1.100.0.0";
                  rustcHash = "sha256-Wp+tPi+ELdcnGeR+ONWNdt+44mB0xkEIPgLX9mo0Cgw=";
                  rustSrcHash = "sha256-vsSi59kUwjc5H53aH1MJddkv2m+xWzx8zDBTyxFvnU4=";
                };

                llvm = {
                  version = "22.1.4_20260825";
                  llvmHash = "sha256-RwDtTrMx1w0uiwhGojOymfQ/lY0quCTOiGdk2L1usKE=";
                  libllvmHash = "sha256-NPoXoSzN/Esjw2kortge9r1SrzBaUkbt83EsxZEpGXs=";
                };
              }
            ];
      in
      {
        packages = {
          llvm = pkgs.callPackage ./pkgs/llvm.nix { };
          libllvm = pkgs.callPackage ./pkgs/libllvm.nix { };
          rust = import ./pkgs/rust {
            inherit (pkgs)
              rust
              callPackage
              lib
              stdenv
              fetchurl
              ;
          };
        };
        checks = builtins.listToAttrs tests;
      }
    );
}
