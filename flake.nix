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
        version = "0.17.0";
        # source = pkgs.fetchFromGitHub {
        #   owner = "kassane";
        #   repo = "zig-mos-bootstrap";
        #   tag = version;
        #   sha256 = "sha256-BLlMq0rOWWymch84NfEXjBZ6She9eniHD/0ssrhXwD0=";
        # };
        defpkg = pkgs.stdenv.mkDerivation (attrs: {
          name = "zig-mos";
          version = "0.17.0";
          pname = "zig";
          src = pkgs.fetchurl {
            url = "https://github.com/kassane/zig-mos-bootstrap/releases/download/${version}/zig-x86_64-linux-musl-baseline.tar.xz";
            hash = "sha256-kws9P6pJfw7USv+/sXnsarDOkKzm/faSebwTbPk/XSw=";
          };
          installPhase = ''
            runHook preInstall
            mkdir -p $out/bin
            cp -r . $out/bin
            runHook postInstall
          '';
        });
      in
      {
        packages.default = defpkg;
      }
    );
}
