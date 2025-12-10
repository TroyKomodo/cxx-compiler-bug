{
  description = "Paravision development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell.override {
        stdenv = pkgs.overrideCC pkgs.gcc14Stdenv pkgs.llvmPackages_20.clang;
      } {
        name = "paravision-shell";

        buildInputs = with pkgs; [
          rustup
          git
          bash
          cmake
          ninja
          opencv
          pkg-config
          nlohmann_json
          gdb
          cmake-format
          valgrind
          llvmPackages_20.clang-tools
          llvmPackages_20.libclang
          llvmPackages_20.libllvm
          openvino
          fmt
          just
          half
          coreutils
        ];

        shellHook = ''
          set -eo pipefail
          export PATH="${pkgs.llvmPackages_20.clang-tools}/bin:$PATH"
          export PKG_CONFIG_PATH="$PKG_CONFIG_PATH:${pkgs.opencv.cxxdev}/lib/pkgconfig"
          export LIBCLANG_PATH="${pkgs.llvmPackages_20.libclang.lib}/lib"
          export BINDGEN_EXTRA_CLANG_ARGS="--sysroot=${pkgs.llvmPackages_20.clang.cc.lib}/lib/clang/20"

          _OV_PATH="${pkgs.openvino.out}/setupvars.sh"
          source <(sed -e 's|/bin/ls|ls|g' \
                      -e "s|BASH_SOURCE|_OV_PATH|g" \
                      "$_OV_PATH")

          source <($openvino_setup)
        '';
      };
    };
}
