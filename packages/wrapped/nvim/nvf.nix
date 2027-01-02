{
  inputs,
  pkgs,
  functions,
}: let
  inherit (functions.import) tree;
  mkNvf = modules:
    (inputs.nvf.lib.neovimConfiguration {
      inherit pkgs modules;
      extraSpecialArgs = {
        nib = inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default;
      };
    }).neovim;

  full = [
    (tree ./config)
    (tree ./modules)
  ];
in
  mkNvf full
