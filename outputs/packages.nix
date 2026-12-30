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
      selfPkg = pkg:
        pkgs.callPackage ../packages/self/${pkg}.nix;
      wrappedPkg = pkg:
        pkgs.callPackage ../packages/wrapped/${pkg}/${pkg}.nix;
    in {
      nvim = nvimPkg "nvf" {inherit inputs pkgs functions;};

      comview = selfPkg "comview" {inherit pkgs;};
      ns = selfPkg "ns" {inherit pkgs;};
      qobine = selfPkg "qobine" {inherit pkgs;};

      broot = wrappedPkg "broot" {inherit pkgs functions;};
      btop = wrappedPkg "btop" {inherit pkgs functions;};
      helix = wrappedPkg "helix" {inherit inputs pkgs functions;};
      monstar = wrappedPkg "monstar" {inherit self inputs pkgs functions;};
      nushell = wrappedPkg "nushell" {inherit self inputs pkgs functions;};
      pqiv = wrappedPkg "pqiv" {inherit pkgs functions;};
      starship = wrappedPkg "starship" {inherit pkgs functions;};
      yt-dlp = wrappedPkg "yt-dlp" {inherit pkgs functions;};
      zathura = wrappedPkg "zathura" {inherit pkgs functions;};
    }
  )
