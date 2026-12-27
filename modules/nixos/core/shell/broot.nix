{
  self,
  pkgs,
  ...
}: let
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) broot;
in {
  environment.systemPackages = [
    (broot.override {
      extraConfig = {
        special_paths = {
          "/persist/.zfs/snapshot/autosnap_*" = {
            list = "never";
          };
        };
      };
      extraVerbs = [
        {
          invocation = "zsnap";
          key = "ctrl-z";
          internal = "focus /persist/.zfs/snapshot";
        }
      ];
    })
  ];
}
