{
  self,
  config,
  pkgs,
  ...
}: let
  nushell = self.packages.${pkgs.stdenv.hostPlatform.system}.nushell.override {
    extraAliases = {
      # zfs list
      zls = "zfs list -o name,used,compressratio,lused,avail";
      zsls = "zfs list -t snapshot -S creation -o name,creation,used,written,refer";
    };
    extraRawEnv =
      # nu
      ''
        source ${
          # zfs extern
          import ./_zfs-extern.nix {inherit pkgs;}
        }
      '';
  };
in {
  programs = {
    nushell = {
      enable = true;
      package = nushell;
    };

    inshellah = {
      enable = true;
      nushellPackage = config.programs.nushell.package;
      extraScrapePackages = config.hjem.users.sumelan.packages;
    };
  };

  environment.shells = [
    "/run/current-system/sw/bin/nu"
    "${nushell}/bin/nu"
  ];

  custom.fileSystem = {
    persist.home.directories = [
      ".config/nushell"
    ];
  };
}
