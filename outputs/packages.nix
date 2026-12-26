{
  self,
  inputs,
  ...
}: let
  inherit (inputs.nixpkgs.lib) genAttrs;
  forAll = genAttrs [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];
  forLinux = genAttrs [
    "x86_64-linux"
    "aarch64-linux"
  ];
  nixpkgsFor = forAll (
    system:
      import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          (_final: prev: {
            # use latest broot
            broot = prev.broot.overrideAttrs (finalAttrs: old: {
              version = "1.63.0";
              src = prev.fetchFromGitHub {
                owner = "Canop";
                repo = "broot";
                tag = "v${finalAttrs.version}";
                hash = "sha256-2fwZV2dxcsSon8jBEKSTXbYlsio4Zz1/JahfYwK2CDE=";
              };
              cargoDeps = prev.rustPlatform.fetchCargoVendor {
                inherit (finalAttrs) src;
                hash = "sha256-s9RsLVDBgnzlkUSKhCjXoqWBNuwzunh/hpHVtE1koG0=";
              };
              checkFlags =
                (old.checkFlags or [])
                ++ [
                  "--skip=verb::execution_builder_tests::tilde_tokens"
                ];
            });

            # TODO: remove once NixOS/nixpkgs#607173 is fixed
            # https://github.com/NixOS/nixpkgs/issues/607173
            gnustep-base = prev.gnustep-base.override {
              clangStdenv = prev.llvmPackages_21.stdenv;
            };
          })
        ];
      }
  );
in
  forLinux (
    system: let
      pkgs = nixpkgsFor.${system};
      functions = import ../lib/functions/functions.nix {inherit pkgs;};

      nvimPkg = pkg:
        pkgs.callPackage ../packages/nvim/${pkg}.nix;
      shellPkg = pkg:
        pkgs.callPackage ../packages/shell/${pkg}.nix;
      wrappedPkg = pkg:
        pkgs.callPackage ../packages/wrapped/${pkg}/${pkg}.nix;
    in {
      nvim = nvimPkg "nvf" {inherit inputs pkgs functions;};

      ns = shellPkg "ns" {inherit pkgs;};

      broot = wrappedPkg "broot" {inherit pkgs functions;};
      btop = wrappedPkg "btop" {inherit pkgs functions;};
      helix = wrappedPkg "helix" {inherit inputs pkgs functions;};
      monstar = wrappedPkg "monstar" {inherit self inputs pkgs functions;};
      nushell = wrappedPkg "nushell" {inherit self inputs pkgs functions;};
      pqiv = wrappedPkg "pqiv" {inherit pkgs functions;};
      ripgrep = wrappedPkg "ripgrep" {inherit pkgs functions;};
      starship = wrappedPkg "starship" {inherit pkgs functions;};
      yt-dlp = wrappedPkg "yt-dlp" {inherit pkgs functions;};
      zathura = wrappedPkg "zathura" {inherit pkgs functions;};
    }
  )
