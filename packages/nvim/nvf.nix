{
  inputs,
  pkgs,
  functions,
}: let
  inherit (functions.import) tree;
  mkNvf = modules:
    (inputs.nvf.lib.neovimConfiguration {
      inherit pkgs modules;
      extraSpecialArgs = {inherit inputs;};
    }).neovim;

  full = [
    (tree ./config)
    (tree ./modules)
  ];
in
  mkNvf full
