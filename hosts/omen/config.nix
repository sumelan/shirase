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
          {
            lastUsedMs = 1798110253947;
            name = "kobo";
            scheme = "sftp";
            uri = "sftp://kobo/";
          }
        ];

        extraBookmarks = [
          {
            icon = "";
            label = "sakura-media";
            path = "/run/user/1000/gvfs/sftp:host=sakura/media/WD4T";
          }
          {
            icon = "";
            label = "kobo-books";
            path = "/run/user/1000/gvfs/sftp:host=kobo/mnt/onboard/.books";
          }
        ];
      };

      ssh.extraConfig =
        ''
          Host syncoid
            HostName 192.168.68.62
            Port 22
        ''
        + ''
          Host kobo
            HostName 192.168.68.53
            User root
            Port 2222
            IdentityFile ~/.ssh/kobo_ssh_ed25519
        '';

      btop.cudaSupport = true;
    };
  };
}
