{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
  };
  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system: f system);
    in
    {
      devShells = forEachSystem (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          overrides = (builtins.fromTOML (builtins.readFile ./rust-toolchain.toml));
        in
        {
          default =
            with pkgs;
            mkShell {
              nativeBuildInputs = [
                alsa-lib
                cargo
                cargo-shear
                clippy
                codespell
                git
                hk
                libclang
                nil
                nixfmt
                pkg-config
                rust-analyzer
                rustc
                rustfmt
                udev
                yamlfmt
              ];
              buildInputs = [
                openssl
              ];
              env.LIBCLANG_PATH = "${pkgs.llvmPackages.libclang.lib}/lib";
              env.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
              env.RUSTC_VERSION = overrides.toolchain.channel;
            };
        }
      );
      formatter = forEachSystem (system: nixpkgs.${system}.nixfmt);
    };
}
