{
  config,
  pkgs,
  ...
}: let
  inherit
    (pkgs.lib)
    mkIf
    getExe'
    getExe
    ;
in {
  security.nix-secrets.secrets = mkIf config.services.borgmatic.enable {
    "borgmatic/encryption" = {};
  };

  services.borgmatic = {
    configurations = let
      settings = {
        checks = [
          {
            name = "repository";
            frequency = "2 weeks";
          }
          {
            name = "archives";
            frequency = "4 weeks";
          }
          {
            name = "data";
            frequency = "6 weeks";
          }
          {
            name = "extract";
            frequency = "6 weeks";
          }
        ];

        keep_daily = 7;
        keep_weekly = 4;
        keep_monthly = 6;

        ssh_command = "ssh -i /root/.ssh/borgbase_ssh_ed25519_key";

        encryption_passcommand =
          # sh
          ''${getExe' pkgs.uutils-coreutils-noprefix.out "cat"} ${config.security.nix-secrets.secrets."borgmatic/encryption".path}'';

        zfs = {
          zfs_command = getExe config.boot.zfs.package;
          mount_command = getExe' pkgs.unixtools.util-linux.out "mount";
          umount_command = getExe' pkgs.unixtools.util-linux.out "umount";
        };
      };
    in {
      backups =
        mkIf config.custom.hardware.hdds.ironWolf
        ({
            patterns = [
              # root patterns
              "R /backups"
            ];
            repositories = [
              {
                label = "backups";
                path = "ssh://l78rf7w1@l78rf7w1.repo.borgbase.com/./repo";
              }
            ];
          }
          // settings);

      books =
        mkIf config.custom.hardware.hdds.westernDigital
        ({
            patterns = [
              # root patterns
              "R /media/WD4T/Books"
            ];
            repositories = [
              {
                label = "Books";
                path = "ssh://zjr3w0e2@zjr3w0e2.repo.borgbase.com/./repo";
              }
            ];
          }
          // settings);

      music =
        mkIf config.custom.hardware.hdds.westernDigital
        ({
            patterns = [
              # root patterns
              "R /media/WD4T/Music"
            ];
            repositories = [
              {
                label = "Music";
                path = "ssh://nla8pagx@nla8pagx.repo.borgbase.com/./repo";
              }
            ];
          }
          // settings);

      videos =
        mkIf config.custom.hardware.hdds.westernDigital
        ({
            patterns = [
              # root patterns
              "R /media/WD4T/Videos"
            ];
            repositories = [
              {
                label = "Videos";
                path = "ssh://mr1bfswl@mr1bfswl.repo.borgbase.com/./repo";
              }
            ];
          }
          // settings);

      voices =
        mkIf config.custom.hardware.hdds.westernDigital
        ({
            patterns = [
              # root patterns
              "R /media/WD4T/Voices"
            ];
            repositories = [
              {
                label = "Voices";
                path = "ssh://jxpfk4r8@jxpfk4r8.repo.borgbase.com/./repo";
              }
            ];
          }
          // settings);
    };
  };
}
