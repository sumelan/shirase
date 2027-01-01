{
  self,
  config,
  pkgs,
  customLib,
  ...
}: let
  inherit
    (pkgs.lib)
    mkEnableOption
    mkOption
    optional
    mkMerge
    ;
  inherit (pkgs.lib.types) str;
  inherit (customLib.niri) hotkey;
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) qobine;
  cfg = config.custom.programs.qobine.dac;
in {
  options.custom = {
    programs.qobine = {
      dac = {
        enable = mkEnableOption "USB-Dac";
        # Get the DAC's card ID, which is the name in [brackets]:
        # cat /proc/asound/cards
        cardID = mkOption {
          type = str;
          default = "";
        };
      };
    };
  };

  config = let
    # Deliberately minimal: loading the system alsa.conf would bring PipeWire back
    alsaConf = pkgs.writeText "asound-exclusive.conf" ''
      pcm.!default {
        type hw
        card "${cfg.cardID}"
      }
      ctl.!default {
        type hw
        card "${cfg.cardID}"
      }
    '';
  in {
    hjem.users.sumelan.packages =
      [qobine]
      ++ optional cfg.enable
      # point qobine's default ALSA device straight at the DAC's hw: device
      (pkgs.writeShellApplication {
        name = "qobine-exclusive";
        runtimeInputs = [qobine];
        text = ''
          export ALSA_CONFIG_PATH=${alsaConf}
          exec "''${@:-qobine-tui}"
        '';
      });

    custom = {
      wayland.windowManager.niri.extraBinds = mkMerge ([
          {
            "Mod+Shift+Q" = {
              _props.hotkey-overlay-title = hotkey {
                color = "#eebebe";
                name = "󰻃  Qobine";
                desc = "Tui, web and rfid player for Qobuz";
              };
              spawn = ["monstar" "--title" "qobine" "-e" "qobine-tui"];
            };
          }
        ]
        ++ optional cfg.enable
        {
          "Mod+Alt+Q" = {
            _props.hotkey-overlay-title = hotkey {
              color = "#eebebe";
              name = "󰻃  Qobine (Exclusive)";
              desc = "Qobine with exclusive mode";
            };
            spawn = ["monstar" "--title" "qobine-exclusive" "-e" "qobine-exclusive"];
          };
        });

      fileSystem = {
        persist.home.directories = [
          ".local/share/qobine"
          ".local/share/qobine-gtk"
        ];
        cache.home.directories = [
          ".cache/qobine"
          ".cache/qobine-gtk"
        ];
      };
    };
  };
}
