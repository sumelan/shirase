{
  inputs,
  pkgs,
  ...
}: let
  kobodl = inputs.kobodl.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  environment.systemPackages = [kobodl];

  custom.fileSystem = {
    cache.home.files = [
      ".config/kobodl.json"
    ];
  };
}
