{
  self,
  pkgs,
  ...
}: let
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) helix;
in {
  environment.systemPackages = [helix];

  custom.fileSystem = {
    persist.home.directories = [
      ".cache/helix" # helix log
    ];
  };
}
