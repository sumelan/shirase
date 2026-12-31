{
  self,
  pkgs,
  ...
}: let
  # NICEHCK NK1 MAX
  # Deliberately minimal: loading the system alsa.conf would bring PipeWire back
  alsaConf = pkgs.writeText "asound-exclusive.conf" ''
    pcm.!default {
      type hw
      card "MAX"
    }
    ctl.!default {
      type hw
      card "MAX"
    }
  '';
in {
  services.pipewire = {
    extraConfig.pipewire."10-bitperfect" = {
      "context.properties" = {
        "default.clock.allowed-rates" = [8000 16000 32000 44100 48000 96000 192000 384000];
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
