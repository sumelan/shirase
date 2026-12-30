{
  self,
  pkgs,
  ...
}: let
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) qobine;
in {
  hjem.users.sumelan = {
    packages = [qobine];
  };

  custom.fileSystem = {
    persist.home.directories = [
      ".local/share/qobine"
      ".local/share/qobine-gtk"
    ];
    cache.home.directories = [
      ".cache/qobine-gtk"
    ];
  };
}
