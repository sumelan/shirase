{
  config,
  pkgs,
  customLib,
  ...
}: let
  inherit (pkgs.lib) concatStringsSep;
  inherit (customLib.niri) hotkey;
in {
  hjem.users.sumelan.rum = {
    programs.dux-shell = {
      inherit (config.programs.dux-shell) enable package;
    };
  };

  environment.sessionVariables = {
    DMS_HIDE_TRAYIDS = concatStringsSep "," [
      "Fcitx"
    ];
  };

  custom = {
    wayland.windowManager.niri = {
      extraBinds = let
        duxKey = desc:
          hotkey {
            color = "#babbf1";
            name = "󰮤  Dux Shell";
            inherit desc;
          };
      in {
        "Mod+Space" = {
          _props.hotkey-overlay-title = duxKey "Application: Toggle Spotlight Bar";
          spawn = ["dms" "ipc" "call" "spotlight-bar" "toggle"];
        };
        "Mod+S" = {
          _props.hotkey-overlay-title = duxKey "Utility: Toggle Scratchpad";
          spawn = ["dms" "ipc" "call" "scratchpad" "toggle" ""];
        };
        "Mod+Shift+S" = {
          _props.hotkey-overlay-title = duxKey "Utility: Move Window to Scratchpad";
          spawn = ["dms" "ipc" "call" "scratchpad" "move" ""];
        };
        "Mod+Ctrl+S" = {
          _props.hotkey-overlay-title = duxKey "Utility: Restore Window from Scratchpad";
          spawn = ["dms" "ipc" "call" "scratchpad" "restore"];
        };
        "Mod+Y" = {
          _props.hotkey-overlay-title = duxKey "Clipboard: Open History";
          spawn = ["dms" "ipc" "call" "clipboard" "toggle"];
        };
        "Mod+W" = {
          _props.hotkey-overlay-title = duxKey "Wallpapers: Toggle";
          spawn = ["dms" "ipc" "call" "dash" "toggle" "wallpaper"];
        };
        "Mod+Shift+Right" = {
          _props.hotkey-overlay-title = duxKey "Wallpapers: Cycle to Next";
          spawn = ["dms" "ipc" "call" "wallpaper" "next"];
        };
        "Mod+Shift+Left" = {
          _props.hotkey-overlay-title = duxKey "Wallpapers: Cycle to Previous";
          spawn = ["dms" "ipc" "call" "wallpaper" "prev"];
        };
        "Mod+D" = {
          _props.hotkey-overlay-title = duxKey "Island: Toggle Home";
          spawn = ["dms" "ipc" "call" "island" "toggle" "home"];
        };
        "Mod+Period" = {
          _props.hotkey-overlay-title = duxKey "Island: Toggle Control Center";
          spawn = ["dms" "ipc" "call" "island" "toggle" "control-center"];
        };
        "Mod+X" = {
          _props.hotkey-overlay-title = duxKey "System: Open Powermenu";
          spawn = ["dms" "ipc" "call" "powermenu" "toggle"];
        };
        "Mod+Comma" = {
          _props.hotkey-overlay-title = duxKey "System: Open settings";
          spawn = ["dms" "ipc" "call" "settings" "toggle"];
        };

        "Print" = {spawn = ["dms" "screenshot" "region"];};
        "Shift+Print" = {spawn = ["dms" "screenshot" "full"];};
        "Alt+Print" = {spawn = ["dms" "screenshot" "window"];};

        # media-key
        "XF86AudioRaiseVolume" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "audio" "increment" "5%"];
        };
        "XF86AudioLowerVolume" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "audio" "decrement" "5%"];
        };
        "XF86AudioMute" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "audio" "mute"];
        };
        "XF86AudioPlay" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "mpris" "playPause"];
        };
        "XF86AudioPrev" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "mpris" "previous"];
        };
        "XF86AudioNext" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "mpris" "next"];
        };
      };

      extraWindow-rule = [
        {
          match = [
            {_props.app-id._raw = ''r#"^dev.duxlabs.files$"#'';}
            {_props.app-id._raw = ''r#"^dev.duxlabs.files.chooser$"#'';}
            {_props.app-id._raw = ''r#"^dev.duxlabs.calendar$"#'';}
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
        {
          match = [
            {_props.app-id._raw = ''r#"^dev.duxlabs.shell$"#'';}
            {_props.title._raw = ''r#"^認証$"#'';} # polkit
          ];
          block-out-from = "screen-capture";
        }
      ];

      extraLayer-rule = [
        {
          match = [
            {_props.namespace._raw = ''r#"^dms:clipboard$"#'';}
          ];
          block-out-from = "screen-capture";
        }
      ];
    };

    fileSystem = {
      persist.home = {
        files = [
          ".config/dms/icc.json"
        ];

        directories = [
          ".config/dms/themes"
        ];
      };

      cache.home.directories = [
        ".cache/dms"
        ".local/state/dms"
      ];
    };
  };
}
