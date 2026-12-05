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
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        version = "0.17.0";
        source = pkgs.fetchFromGitHub {
          owner = "kassane";
          repo = "zig-mos-bootstrap";
          tag = version;
          sha256 = "sha256-BLlMq0rOWWymch84NfEXjBZ6She9eniHD/0ssrhXwD0=";
        };
      in
      {
        packages.default = pkgs.stdenv.mkDerivation (attrs: {
          name = "zig-mos";
          inherit version;
          pname = "zig-mos-${version}";

          TRIPLE = "native-linux-gnu";
          CPU = "baseline";
          ZIG_GLOBAL_CACHE_DIR = "./zig-cache";

          buildInputs = with pkgs; [
            cmake
            # gnumake
            ninja
            pkg-config
            python3
          ];
          src = source;
          phases = [
            "unpackPhase"
            "patchPhase"
            "updateAutotoolsGnuConfigScriptsPhase"
            "buildPhase"
            "installPhase"
            "fixupPhase"
          ];
          buildPhase = ''
            runHook preBuild

            chmod +x ./build
            CMAKE_BUILD_PARALLEL_LEVEL="$NIX_BUILD_CORES" ZIG_GLOBAL_CACHE_DIR="./zig-cache" ./build "$TRIPLE" "$CPU"

            runHook postBuild
          '';
          installPhase = ''
            runHook preInstall

            mkdir -p $out/bin
            cp out/zig-"$TRIPLE"-"$CPU"/* $out/bin

            ls -l

            runHook postInstall
          '';
        });
      }
    );
}
