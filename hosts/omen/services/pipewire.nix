{
  config,
  pkgs,
  ...
}: let
  inherit (pkgs.lib) mkIf;
  cfg = config.custom.programs.qobine.dac;
in {
  custom = {
    programs.qobine.dac = {
      enable = true;
      cardID = "H0"; # USB-Audio - Shanling H0. Change to `SE` when using ifi audio uno
    };
  };

  # `grep -E 'Format|Rates' /proc/asound/card*/stream*`
  services.pipewire = {
    extraConfig.pipewire."10-bitperfect" = mkIf cfg.enable {
      "context.properties" = {
        "default.clock.allowed-rates" = [64000 128000 44100 48000 88200 96000 176400 192000 352800 384000 705600 768000];
      };
    };
  };
}
