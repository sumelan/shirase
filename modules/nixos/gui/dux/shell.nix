{
  inputs,
  pkgs,
  ...
}: {
  programs.dux-shell = {
    enable = true;
    package = inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.default;
    systemd = {
      enable = true;
      target = "graphical-session.target";
      restartIfChanged = true;
    };
    plugins = {
      quickCapture.enable = true;
      dankKDEConnect.enable = true;
      modernClock.enable = true;
      fcitx5Indicator.enable = true;
    };
  };
}
