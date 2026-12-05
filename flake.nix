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
                libglvnd
                libx11
                libxcb
                libxcursor
                libxext
                libxi
                libxkbcommon
                libxrandr
                libxrender
                nil
                nixfmt
                pipewire
                pkg-config
                rust-analyzer
                rustc
                rustfmt
                udev
                vulkan-loader
                wayland
                yamlfmt
              ];
              buildInputs = [
                openssl
              ];
              env.LD_LIBRARY_PATH = "${
                pkgs.lib.makeLibraryPath (
                  with pkgs;
                  [
                    wayland
                    libxkbcommon
                    libglvnd
                    vulkan-loader
                    libx11
                    libxcursor
                    libxi
                    libxrandr
                    libxrender
                    libxext
                    libxcb
                  ]
                )
              }:/run/opengl-driver/lib";
              env.ALSA_PLUGIN_DIR = "${pkgs.pipewire}/lib/alsa-lib";
              env.XDG_DATA_DIRS = "/run/opengl-driver/share:$XDG_DATA_DIRS";
              env.LIBCLANG_PATH = "${pkgs.llvmPackages.libclang.lib}/lib";
              env.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
              env.RUSTC_VERSION = overrides.toolchain.channel;
            };
        }
      );
      formatter = forEachSystem (system: nixpkgs.${system}.nixfmt);
    };
}
