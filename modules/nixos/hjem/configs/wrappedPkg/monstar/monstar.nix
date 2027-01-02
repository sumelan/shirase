{
  inputs,
  pkgs,
  customLib,
  functions,
  ...
}: let
  inherit (pkgs.lib) mapAttrsToList concatStringsSep;
  inherit (functions.print) wrappedConfig;
  inherit (customLib.niri) hotkey;

  pkg = inputs.monstar.packages.${pkgs.stdenv.hostPlatform.system}.default;

  monstarConfig = let
    cfg = import ./_config.nix {};
    binds = import ./_binds.nix {};
    configLines = mapAttrsToList (k: v: "${k} = ${toString v}") cfg;
    bindsLines = mapAttrsToList (k: v: "keybind = ${k}=${v}") binds;
  in
    pkgs.writeText "monstar-wrapped-config" (concatStringsSep "\n" (configLines ++ bindsLines));

  fontDirectories = [
    pkgs.nerd-fonts._0xproto
  ];

  printPkg = wrappedConfig monstarConfig {
    name = "monstar-print-config";
    lang = "ini";
  };

  monstar = pkgs.symlinkJoin {
    name = "monstar";
    paths = [pkg];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/monstar-print-config $out/bin/monstar-print-config

      wrapProgram $out/bin/monstar \
        --add-flags "--config ${monstarConfig}" \
        --set FONTCONFIG_FILE ${pkgs.makeFontsConf {inherit fontDirectories;}}
    '';
    meta = {
      mainProgram = "monstar";
      description = "Wrapped Monstar package with helper scripts to print the config";
    };
  };
in {
  hjem.users.sumelan = {
    packages = [monstar];

    xdg.mime-apps.default-applications = {
      "x-scheme-handler/terminal" = "dev.rockorager.monstar.desktop";
    };
  };

  environment.sessionVariables = {
    TERMINAL = "monstar";
  };

  # fix opening terminal for nautilus by using xdg-terminal-exec spec
  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = ["dev.rockorager.monstar.desktop"];
    };
  };

  custom.wayland.windowManager.niri.extraBinds = {
    "Mod+Return" = {
      _props.hotkey-overlay-title = hotkey {
        color = "#f4b8e4";
        name = "  Monstar";
        desc = "Terminal Emulator";
      };
      spawn = ["monstar"];
    };
  };
}
