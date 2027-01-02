{
  pkgs,
  functions,
  ...
}: let
  inherit (pkgs.lib) genAttrs;
  inherit (functions.print) wrappedConfig;

  pqivConfigPath = import ./_config.nix {inherit pkgs;};
  printPkg = wrappedConfig (pqivConfigPath + "/pqivrc") {
    name = "pqiv-print-config";
    lang = "ini";
  };

  pqiv = pkgs.symlinkJoin {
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
  };
in {
  hjem.users.sumelan = {
    packages = [pqiv];

    xdg.mime-apps.removed-associations = genAttrs [
      "video/mp4"
    ] (_: "pqiv.desktop");
  };

  custom.wayland.windowManager.niri.extraWindow-rule = [
    {
      match = [
        {_props.app-id._raw = ''r#"^pqiv$"#'';}
      ];
      default-column-width._children = [
        {proportion = 0.450000;}
      ];
      default-window-height._children = [
        {proportion = 0.450000;}
      ];
      open-floating = true;
      opacity = 1.000000;
    }
  ];
}
