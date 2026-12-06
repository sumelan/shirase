{
  inputs,
  pkgs,
  ...
}: {
  hjem.users.sumelan = {
    packages = [
      inputs.kobodl.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  custom.fileSystem = {
    cache.home.files = [
      ".config/kobodl.json"
    ];
  };
}
