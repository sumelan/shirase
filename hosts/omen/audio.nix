_: {
  custom = {
    programs.qobine.dac = {
      enable = true;
      cardID = "SE"; # iFi Audio Uno
    };
  };

  # `grep -E 'Format|Rates' /proc/asound/card*/stream*`
  services.pipewire = {
    extraConfig.pipewire."10-bitperfect" = {
      "context.properties" = {
        "default.clock.allowed-rates" = [44100 48000 88200 96000 176400 192000 352800 384000];
      };
    };
  };
}
