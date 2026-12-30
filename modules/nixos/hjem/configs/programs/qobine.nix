{
  self,
  pkgs,
  customLib,
  ...
}: let
  inherit (customLib.niri) hotkey;
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) qobine;
in {
  hjem.users.sumelan = {
    packages = [qobine];
  };

  custom = {
    wayland.windowManager.niri.extraBinds = {
      "Mod+Shift+Q" = {
        _props.hotkey-overlay-title = hotkey {
          color = "#ef9f76";
          name = "󰻃  Qobine";
          desc = "Tui, web and rfid player for Qobuz";
        };
        spawn = ["monstar" "--title" "qobine" "-e" "qobine-tui"];
      };
    };

    fileSystem = {
      persist.home.directories = [
        ".local/share/qobine"
        ".local/share/qobine-gtk"
      ];
      cache.home.directories = [
        ".cache/qobine-gtk"
      ];
    };
  };
}
