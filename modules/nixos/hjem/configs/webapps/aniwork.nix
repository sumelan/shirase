{
  inputs,
  pkgs,
  ...
}: {
  hjem.users.sumelan = let
    base = "https://ani.work";
    browser = "helium";
    browserPkg = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;

    aniwork = pkgs.writeShellApplication {
      name = "aniwork";
      runtimeInputs = [browserPkg];
      text = ''
        url="''${1:-${base}/home}"
        shift || true
        exec ${browser} \
          --app="$url" \
          --user-data-dir="$HOME/.local/share/webapp/aniwork" \
          --class=Aniwork \
          --no-first-run \
          --no-default-browser-check \
          "$@"
      '';
    };

    aniworkIcon = pkgs.fetchurl {
      url = "https://cdn.ani.work/site_uploads/files/000/000/006/512/c4d8658d4d4e6b72.png";
      hash = "sha256-zYlYRvGb2gLDuZfanYzbR/sO9WtoQBeM5iTrmP5NwSE=";
    };

    aniworkIconTheme = pkgs.runCommand "aniwork-icon" {} ''
      install -Dm644 ${aniworkIcon} \
        $out/share/icons/hicolor/512x512/apps/aniwork.png
    '';

    mkAction = name: path: {
      inherit name;
      exec = ''${aniwork}/bin/aniwork "${base}/${path}"'';
    };

    aniworkDesktop = pkgs.makeDesktopItem {
      name = "aniwork";
      desktopName = "Aniwork Network";
      genericName = "Social";
      comment = "Aniwork Network (Mastodon)";
      exec = "${aniwork}/bin/aniwork %U";
      icon = "aniwork";
      terminal = false;
      type = "Application";
      categories = ["Network" "InstantMessaging"];
      keywords = ["aniwork" "mastodon" "fediverse" "social" "ani.work"];
      startupNotify = true;
      startupWMClass = "Aniwork";
      actions = {
        compose = mkAction "Compose new post" "publish";
        notifications = mkAction "Notifications" "notifications";
        explore = mkAction "Explore" "explore";
      };
    };
  in {
    packages = [
      aniwork
      aniworkIconTheme
      aniworkDesktop
    ];
  };

  custom.fileSystem = {
    persist.home.directories = [
      ".local/share/webapp/aniwork"
    ];
  };
}
