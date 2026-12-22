_: {
  imports = [
    ../../modules/nixos/game/steam.nix
    ../../modules/nixos/hardware/qmk.nix
    ../../modules/nixos/hardware/trackpad.nix
    ../../modules/nixos/services/syncoid.nix
  ];

  networking.hostId = "8425e349";

  custom = {
    wayland.windowManager.niri = {
      extraBinds = {
        "XF86MonBrightnessUp" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "brightness" "increment" "5%" "software:DP-1"];
        };
        "XF86MonBrightnessDown" = {
          _props.allow-when-locked = true;
          spawn = ["dms" "ipc" "call" "brightness" "decrement" "5%" "software:DP-1"];
        };
      };

      xwayland = true;
    };

    programs = {
      dux-files = {
        servers = [
          {
            lastUsedMs = 1797943831010;
            name = "sakura";
            scheme = "sftp";
            uri = "sftp://sakura/";
          }
        ];

        extraBookmarks = [
          {
            icon = "";
            label = "media";
            path = "/run/user/1000/gvfs/sftp:host=sakura/media/WD4T";
          }
        ];
      };

      ssh.extraConfig = ''
        Host syncoid
          HostName 192.168.68.62
          Port 22
      '';

      btop.cudaSupport = true;
    };
  };
}
