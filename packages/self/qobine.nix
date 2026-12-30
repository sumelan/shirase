{
  pkgs,
  withTui ? true,
  withGui ? true,
}: let
  inherit (pkgs) lib;
  appId = "io.github.sofusa.qobine";
in
  assert withTui || withGui;
    pkgs.rustPlatform.buildRustPackage (finalAttrs: {
      pname = "qobine";
      version = "2026-12-03";

      src = pkgs.fetchFromGitHub {
        owner = "SofusA";
        repo = "qobine";
        tag = "v${finalAttrs.version}";
        hash = "sha256-Ui3kJQretW9fdrS4UD34QZV8DGSXATDPOR/8qbFFhps=";
      };

      strictDeps = true;
      __structuredAttrs = true;

      cargoHash = "sha256-LkZoF1nSyfMGpXHz6gUF//0ASOCLlQZDhhXkxC5av/A=";

      cargoBuildFlags =
        lib.optionals withTui ["--package=tui-module"]
        ++ lib.optionals withGui ["--package=gtk-module"];

      doCheck = false;

      nativeBuildInputs =
        [
          pkgs.pkg-config
          pkgs.protobuf
        ]
        ++ lib.optionals withGui [
          pkgs.copyDesktopItems
          pkgs.wrapGAppsHook4
        ];

      buildInputs =
        [
          pkgs.alsa-lib
          pkgs.aws-lc
          pkgs.openssl
          pkgs.sqlite
        ]
        ++ lib.optionals withGui [
          pkgs.glib-networking
          pkgs.gtk4
          pkgs.libadwaita
          pkgs.webkitgtk_6_0
        ];

      desktopItems = lib.optionals withGui [
        (pkgs.makeDesktopItem {
          name = appId;
          desktopName = "Qobine";
          comment = "Unofficial client for Qobuz";
          exec = "qobine-gtk";
          icon = appId;
          categories = ["AudioVideo" "Audio" "Music" "Player"];
          startupNotify = true;
        })
      ];

      postInstall = lib.optionalString withGui ''
        install -Dm644 flatpak/icon.svg $out/share/icons/hicolor/scalable/apps/${appId}.svg
      '';

      meta = {
        description = "Tui, web and rfid player for Qobuz";
        homepage = "https://github.com/SofusA/qobine";
        changelog = "https://github.com/SofusA/qobine/releases/tag/v${finalAttrs.version}";
        license = lib.licenses.gpl3Only;
        maintainers = with lib.maintainers; [sumelan];
        platforms = lib.platforms.linux;
        mainProgram =
          if withTui
          then "qobine-tui"
          else "qobine-gtk";
      };
    })
