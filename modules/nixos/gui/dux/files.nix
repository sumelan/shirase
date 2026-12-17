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
        inherit (jsonFmt) type;
        default = {};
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
              version = 2;
              bookmarks = [
                {
                  icon = "";
                  label = "recent";
                  path = "recent:///";
                }
                {
                  icon = "";
                  label = "Documents";
                  path = "/home/sumelan/Documents";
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
                  label = "Screenshots";
                  path = "/home/sumelan/Pictures/Screenshots";
                }
                {
                  icon = "";
                  label = "Projects";
                  path = "/home/sumelan/Projects";
                }
                {
                  icon = "";
                  label = "Videos";
                  path = "/home/sumelan/Videos";
                }
                {
                  icon = "";
                  label = "Downloads";
                  path = "/home/sumelan/Downloads";
                }
                {
                  icon = "";
                  label = "trash";
                  path = "trash:///";
                }
                cfg.extraBookmarks
              ];
            };
          };

          "dfiles/servers.json" = {
            source = jsonFmt.generate "servers.json" cfg.servers;
          };

          "dfiles/ui-settings.json" = {
            generator = jsonFmt.generate "ui-settings.json";
            value = {
              animationDuration = 250;
              clickToOpen = "double";
              closeBehavior = "quit";
              colorSource = "auto";
              confirmTrash = false;
              customThemeFile = "";
              defaultSort = "name";
              defaultSortDescending = false;
              defaultView = "columns";
              dragAction = "auto";
              enableRippleEffects = true;
              extractOnOpen = true;
              focusRingColor = "primary";
              focusRingEnabled = true;
              focusRingWidth = 1.5;
              folderCounts = true;
              foldersFirst = true;
              fontScale = 1;
              fontWeight = 400;
              gtkBookmarksOffered = true;
              language = "";
              listTyping = "jump";
              mountOnClick = true;
              networkThumbnails = false;
              openLocationIn = "current";
              presetTheme = "purple";
              radiusStrength = 50;
              recentFiles = true;
              reduceMotion = false;
              registerFileManager = true;
              rememberFolderViews = true;
              searchExcludes = [];
              searchHidden = false;
              showHidden = false;
              showSystemPartitions = false;
              sidebarCollapsed = false;
              springBounce = 1;
              terminal = "";
              themeMode = "auto";
              thumbnailSizeLimitMb = 64;
              thumbnails = true;
              vimKeys = true;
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

    custom.fileSystem = {
      persist.home.directories = [
        ".local/share/gvfs-metadata" # folder preferences such as view mode and sort order
      ];
      cache.home.directories = [
        ".cache/thumbnails" # thumbnail cache
      ];
    };
  };
}
