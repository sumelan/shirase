{
  pkgs,
  functions,
  extraOptions ? "",
  extraActions ? "",
  extraKeybindings ? "",
  extraRawConfig ? "",
}: let
  inherit (functions.print) wrappedConfig;

  pqivConfigPath = import ./_config.nix {
    inherit
      pkgs
      extraOptions
      extraActions
      extraKeybindings
      extraRawConfig
      ;
  };

  printPkg = wrappedConfig (pqivConfigPath + "/pqivrc") {
    name = "pqiv-print-config";
    lang = "ini";
  };
in
  pkgs.symlinkJoin {
    name = "pqiv";
    paths = [pkgs.pqiv];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/pqiv-print-config $out/bin/pqiv-print-config

      wrapProgram $out/bin/pqiv \
        --set PQIVRC_PATH ${pqivConfigPath}
    '';
    meta = {
      mainProgram = "pqiv";
      description = "Wrapped pqiv package with helper scripts to print the config";
    };
  }
