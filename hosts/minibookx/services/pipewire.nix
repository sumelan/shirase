{
  config,
  pkgs,
  customLib,
  ...
}: let
  inherit (pkgs.lib) mkIf;
  cfg = config.custom.programs.qobine.dac;
in {
  custom = {
    programs.qobine.dac = {
      enable = false;
      cardID = "MAX"; # NICEHCK NK1 MAX
    };
  };

  services.pipewire = {
    extraConfig.pipewire."10-bitperfect" = mkIf cfg.enable {
      "context.properties" = {
        "default.clock.allowed-rates" = [8000 16000 32000 44100 48000 96000 192000 384000];
      };
    };

    wireplumber.extraConfig = let
      inherit (customLib.wireplumber) rename;
    in {
      # Rename ALSA devices
      "10-speaker-rename" = rename {
        old = "alsa_output.pci-0000_00_1f.3.analog-stereo";
        new = "Built-in Speakers";
      };
      "10-input-rename" = rename {
        old = "alsa_input.pci-0000_00_1f.3.analog-stereo";
        new = "Built-in Mic";
      };
    };
  };
}
