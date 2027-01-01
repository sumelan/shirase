_: {
  custom = {
    programs.qobine.dac = {
      enable = true;
      cardID = "H0"; # USB-Audio - Shanling H0
    };
  };
  # ifi audio uno: `SE`

  # `grep -E 'Format|Rates' /proc/asound/card*/stream*`
  services.pipewire = {
    extraConfig.pipewire."10-bitperfect" = {
      "context.properties" = {
        "default.clock.allowed-rates" = [64000 128000 44100 48000 88200 96000 176400 192000 352800 384000 705600 768000];
      };
    };
  };
}
