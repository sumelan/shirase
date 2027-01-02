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
      selfPkg = pkg:
        pkgs.callPackage ../packages/self/${pkg}.nix;
      nvimPkg = pkg:
        pkgs.callPackage ../packages/wrapped/nvim/${pkg}.nix;
      wrappedPkg = pkg:
        pkgs.callPackage ../packages/wrapped/${pkg}/${pkg}.nix;
    in {
      comview = selfPkg "comview" {inherit pkgs;};
      ns = selfPkg "ns" {inherit pkgs;};
      qobine = selfPkg "qobine" {inherit pkgs;};

      nvim = nvimPkg "nvf" {inherit inputs pkgs functions;};
      broot = wrappedPkg "broot" {inherit pkgs functions;};
      helix = wrappedPkg "helix" {inherit inputs pkgs functions;};
      nushell = wrappedPkg "nushell" {inherit self inputs pkgs functions;};
      starship = wrappedPkg "starship" {inherit pkgs functions;};
    }
  )
