{
  inputs = {
    flake-compat = {
      url = "github:NixOS/flake-compat";
      flake = false;
    };

    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs = {
        systems.follows = "systems";
      };
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    systems.url = "github:nix-systems/default";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      ...
    }: flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        definePackage = version: hash: {
          "${version}" = pkgs.stdenv.mkDerivation (attrs: {
            name = "zig-mos";
            inherit version;
            pname = "zig";
            src = pkgs.fetchurl {
              url = "https://github.com/kassane/zig-mos-bootstrap/releases/download/${version}/zig-x86_64-linux-musl-baseline.tar.xz";
              inherit hash;
            };
            installPhase = ''
              runHook preInstall
              mkdir -p $out/bin
              cp -r . $out/bin
              runHook postInstall
            '';
          });
        };

        defineDefaultPackage = version: hash: {
          "default" = pkgs.stdenv.mkDerivation (attrs: {
            name = "zig-mos";
            inherit version;
            pname = "zig";
            src = pkgs.fetchurl {
              url = "https://github.com/kassane/zig-mos-bootstrap/releases/download/${version}/zig-x86_64-linux-musl-baseline.tar.xz";
              inherit hash;
            };
            installPhase = ''
              runHook preInstall
              mkdir -p $out/bin
              cp -r . $out/bin
              runHook postInstall
            '';
          });
        };

        packages = (
          defineDefaultPackage "0.17.0" "sha256-kws9P6pJfw7USv+/sXnsarDOkKzm/faSebwTbPk/XSw="
        ) // (
          definePackage "0.17.0" "sha256-kws9P6pJfw7USv+/sXnsarDOkKzm/faSebwTbPk/XSw="
        );
      in {
        inherit packages;
      }
    );
}
