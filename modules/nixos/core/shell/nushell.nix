{
  self,
  config,
  pkgs,
  ...
}: let
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) nushell;
in {
  environment.shells = [
    "/run/current-system/sw/bin/nu"
    "${nushell}/bin/nu"
  ];

  programs = {
    nushell = {
      enable = true;
      package = nushell;
    };

    inshellah = {
      enable = true;
      nushellPackage = config.programs.nushell.package;
    };
  };
}
