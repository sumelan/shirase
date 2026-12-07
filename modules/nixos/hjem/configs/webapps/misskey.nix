{
  inputs,
  pkgs,
  ...
}: {
  hjem.users.sumelan = let
    browser = "helium";
    browserPkg = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;

    misskey = pkgs.writeShellApplication {
      name = "misskey-io";
      runtimeInputs = [browserPkg];
      text = ''
        url="''${1:-https://misskey.io/}"
        shift || true
        exec ${browser} \
          --app="$url" \
          --user-data-dir="$HOME/.local/share/webapp/misskey-io" \
          --class=MisskeyIO \
          --no-first-run \
          --no-default-browser-check \
          "$@"
      '';
    };

    misskeyIcon = pkgs.fetchurl {
      url = "https://misskey.io/static-assets/icons/512.png";
      hash = "sha256-Zbc0Bmp2f7/2+eFJfr3c3O7hEZDfvOaqGm4e2x+DJDI=";
    };

    misskeyIconTheme = pkgs.runCommand "misskey-io-icon" {} ''
      install -Dm644 ${misskeyIcon} \
        $out/share/icons/hicolor/512x512/apps/misskey-io.png
    '';

    misskeyDesktop = pkgs.makeDesktopItem {
      name = "misskey-io";
      desktopName = "Misskey.io";
      genericName = "Social";
      comment = "Misskey.io — 分散型SNS";
      exec = "${misskey}/bin/misskey-io %U";
      icon = "misskey-io";
      terminal = false;
      type = "Application";
      categories = ["Network" "Chat" "InstantMessaging"];
      keywords = ["misskey" "sns" "fediverse" "social" "misskey.io"];
      startupNotify = true;
      startupWMClass = "MisskeyIO";
      actions = {
        safemode = {
          name = "Safemode";
          exec = ''${misskey}/bin/misskey-io "https://misskey.io/?safemode=true"'';
        };
      };
    };
  in {
    packages = [
      misskey
      misskeyIconTheme
      misskeyDesktop
    ];
  };

  custom.fileSystem = {
    persist.home.directories = [
      ".local/share/webapp/misskey-io"
    ];
  };
}
