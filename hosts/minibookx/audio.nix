_: {
  custom = {
    programs.qobine.dac = {
      enable = false;
      cardID = "MAX"; # NICEHCK NK1 MAX
    };
  };

  services.pipewire = {
    extraConfig.pipewire."10-bitperfect" = {
      "context.properties" = {
        "default.clock.allowed-rates" = [8000 16000 32000 44100 48000 96000 192000 384000];
      };
    };
  };
}
