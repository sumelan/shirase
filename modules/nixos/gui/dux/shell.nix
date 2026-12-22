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
      dankKDEConnect.enable = true;
      absPlayer.enable = true;
      quickCapture.enable = true;
    };
  };

  environment.systemPackages = [
    # absPlayer dependency
    pkgs.python3
    pkgs.libsecret
  ];

  custom.fileSystem = {
    persist.home.directories = [
      ".config/audiobookshelf-plugin"
    ];
  };
}
