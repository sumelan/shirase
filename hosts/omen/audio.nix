{
  self,
  pkgs,
  ...
}: let
  # iFi Audio Uno
  # Deliberately minimal: loading the system alsa.conf would bring PipeWire back
  alsaConf = pkgs.writeText "asound-exclusive.conf" ''
    pcm.!default {
      type hw
      card "SE"
    }
    ctl.!default {
      type hw
      card "SE"
    }
  '';
in {
  services.pipewire = {
    extraConfig.pipewire."10-bitperfect" = {
      "context.properties" = {
        "default.clock.allowed-rates" = [44100 48000 88200 96000 176400 192000 352800 384000];
      };
    };
  };

  hjem.users.sumelan = {
    packages = let
      inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) qobine;
    in [
      (pkgs.writeShellApplication {
        name = "qobine-exclusive";
        runtimeInputs = [qobine];
        text = ''
          export ALSA_CONFIG_PATH=${alsaConf}
          exec "''${@:-qobine-tui}"
        '';
      })
    ];
  };
}
