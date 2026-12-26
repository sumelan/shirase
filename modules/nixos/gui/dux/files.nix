{
  config,
  pkgs,
  ...
}: let
  inherit (pkgs.lib) mkOption;
  inherit (pkgs.lib.types) listOf;
  jsonFmt = pkgs.formats.json {};
  cfg = config.custom.programs.dux-files;
in {
  options.custom = {
    programs.dux-files = {
      servers = mkOption {
        type = listOf jsonFmt.type;
        default = [];
      };
      extraBookmarks = mkOption {
        type = listOf jsonFmt.type;
        default = [];
      };
    };
  };

  config = {
    programs.dux-files = {
      enable = true;
      systemd = {
        enable = true;
        target = "graphical-session.target";
        restartIfChanged = true;
      };
      portal = {
        enable = true;
      };
    };

    xdg.portal = {
      config.common = {
        "org.freedesktop.impl.portal.FileChooser" = ["dfiles"];
      };
    };

    hjem.users.sumelan = {
      packages = builtins.attrValues {
        inherit
          (pkgs)
          file-roller
          libheif # HEIC image preview
          p7zip-rar # support for encrypted archives
          webp-pixbuf-loader # for webp thumbnails
          ;
      };

      xdg = {
        config.files = {
          "dfiles/bookmarks.json" = {
            generator = jsonFmt.generate "bookmarks.json";
            value = {
              bookmarks =
                [
                  {
                    icon = "";
                    label = "recent";
                    path = "recent:///";
                  }
                  {
                    icon = "";
                    label = "sumelan";
                    path = "/home/sumelan";
                  }
                  {
                    icon = "";
                    label = "Documents";
                    path = "/home/sumelan/Documents";
                  }
                  {
                    icon = "";
                    label = "Downloads";
                    path = "/home/sumelan/Downloads";
                  }
                  {
                    icon = "";
                    label = "Music";
                    path = "/home/sumelan/Music";
                  }
                  {
                    icon = "";
                    label = "Pictures";
                    path = "/home/sumelan/Pictures";
                  }
                  {
                    icon = "";
                    label = "Videos";
                    path = "/home/sumelan/Videos";
                  }
                  {
                    icon = "";
                    label = "trash";
                    path = "trash:///";
                  }
                ]
                ++ cfg.extraBookmarks;
              version = 2;
            };
          };

          "dfiles/servers.json" = {
            source = jsonFmt.generate "servers.json" cfg.servers;
          };

          "dfiles/ui-settings.json" = {
            generator = jsonFmt.generate "ui-settings.json";
            value = {
              archiveOpen = "browse";
              blurEnabled = false;
              clickToOpen = "double";
              closeBehavior = "quit";
              colorSource = "auto";
              confirmTrash = false;
              customThemeFile = "";
              dateFormat = "locale";
              defaultSort = "name";
              defaultSortDescending = false;
              defaultView = "columns";
              density = "comfortable";
              displayFontFamily = "";
              dragAction = "auto";
              enableRippleEffects = true;
              fileNameSize = 14;
              floatingWindowForegroundLayers = true;
              floatingWindowForegroundTransparency = 1;
              floatingWindowTransparency = 1;
              focusRingColor = "primary";
              focusRingEnabled = true;
              focusRingWidth = 1.5;
              folderCounts = true;
              foldersFirst = true;
              fontFamily = "";
              fontScale = 1;
              fontSource = "auto";
              fontWeight = 400;
              gtkBookmarksOffered = true;
              hiddenLast = true;
              language = "";
              listTyping = "jump";
              monoFontFamily = "";
              motionDuration = 0;
              mountOnClick = true;
              networkThumbnails = false;
              newTabFolder = "current";
              newWindowFolder = "current";
              openLocationIn = "current";
              opener = "";
              presetTheme = "purple";
              radiusStrength = 50;
              recentFiles = true;
              reduceMotion = false;
              registerFileManager = true;
              rememberFolderViews = true;
              searchExcludes = [];
              searchHidden = false;
              settingsWindow = "inline";
              showDevicesSidebar = false;
              showExtensions = true;
              showGameFolders = true;
              showGamePrefixes = true;
              showGameSettingsFolders = true;
              showGamesSidebar = true;
              showHeroicGames = true;
              showHidden = false;
              showLutrisGames = true;
              showNetworkSidebar = true;
              showSteamGames = true;
              showSystemPartitions = false;
              showUnmountedNetworkMounts = true;
              sidebarCollapsed = false;
              springBounce = 1;
              startupFolder = "home";
              terminal = "";
              themeMode = "auto";
              thumbnailSizeLimitMb = 64;
              thumbnails = true;
              vimKeys = true;
              windowLayout = "integrated";
              windowTitleBars = false;
            };
          };
        };

        # fix mimetype associations
        mime-apps.default-applications = {
          "inode/directory" = "dev.duxlabs.files.desktop";
          "application/zip" = "org.gnome.FileRoller.desktop";
          "application/vnd.rar" = "org.gnome.FileRoller.desktop";
          "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
          "application/x-bzip2-compressed-tar" = "org.gnome.FileRoller.desktop";
          "application/x-tar" = "org.gnome.FileRoller.desktop";
        };
      };
    };

    custom = {
      wayland.windowManager.niri.extraWindow-rule = [
        {
          match = [
            {_props.app-id._raw = ''r#"^dev.duxlabs.files.chooser$"#'';}
          ];
          default-column-width._children = [
            {proportion = 0.500000;}
          ];
          default-window-height._children = [
            {proportion = 0.500000;}
          ];
          open-floating = true;
          block-out-from = "screen-capture";
        }
      ];
      fileSystem = {
        persist.home.directories = [
          ".local/share/gvfs-metadata" # folder preferences such as view mode and sort order
        ];
        cache.home.directories = [
          ".cache/thumbnails" # thumbnail cache
        ];
      };
    };
  };
}
