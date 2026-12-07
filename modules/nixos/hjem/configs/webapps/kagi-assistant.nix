{
  inputs,
  pkgs,
  ...
}: {
  hjem.users.sumelan = let
    browser = "helium";
    browserPkg = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;

    kagi-assistant = pkgs.writeShellApplication {
      name = "kagi-assistant";
      runtimeInputs = [browserPkg];
      text = ''
        exec ${browser} \
          --app="https://assistant.kagi.com" \
          --user-data-dir="$HOME/.local/share/webapp/kagi-assistant" \
          --class=KagiAssistant \
          --no-first-run \
          --no-default-browser-check \
          "$@"
      '';
    };

    kagiIcon = pkgs.fetchurl {
      url = "https://assistant.kagi.com/apple-touch-icon-assistant.png";
      hash = "sha256-/F4aznD8nrpKHhT5JJERREzZsLbRDrrLTgPMbZVhyRg=";
    };

    kagiIconTheme = pkgs.runCommand "kagi-assistant-icon" {} ''
      install -Dm644 ${kagiIcon} \
        $out/share/icons/hicolor/512x512/apps/kagi-assistant.png
    '';

    kagi-desktop = pkgs.makeDesktopItem {
      name = "kagi-assistant";
      desktopName = "Kagi Assistant";
      genericName = "AI Assistant";
      comment = "Kagi Assistant as a standalone web app";
      exec = "${kagi-assistant}/bin/kagi-assistant %U";
      icon = "kagi-assistant"; # matches the filename in the theme dir
      categories = ["Network" "Utility"];
      keywords = ["kagi" "assistant" "ai" "chat"];
      startupNotify = true;
      startupWMClass = "KagiAssistant";
      terminal = false;
      type = "Application";
    };
  in {
    packages = [
      kagi-assistant
      kagiIconTheme
      kagi-desktop
    ];
  };

  custom.fileSystem = {
    persist.home.directories = [
      ".local/share/webapp/kagi-assistant"
    ];
  };
}
