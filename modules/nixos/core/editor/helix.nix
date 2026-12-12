{
  self,
  config,
  pkgs,
  ...
}: let
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) helix;
in {
  environment.systemPackages = [
    (
      helix.override {
        extraLang = {
          language-server.nixd.config.nixd = let
            inherit (config.networking) hostName;
            flake = "/persist/home/sumelan/Projects/shirase";

            inputs =
              # nix
              ''(removeAttrs (import "${flake}/.tack") ["__functor" "_meta" "_patched"])'';

            myFlake =
              # nix
              ''(builtins.getFlake "${flake}")'';
          in {
            nixpkgs.expr =
              # nix
              ''import ${inputs}.nixpkgs { }'';
            options = {
              nixos.expr =
                # nix
                ''${myFlake}.nixosConfigurations.${hostName}.options'';
            };
          };
        };
      }
    )
  ];

  custom.fileSystem = {
    cache.home.directories = [
      # helix log
      ".cache/helix"
    ];
  };
}
