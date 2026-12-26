{
  self,
  pkgs,
  ...
}: let
  inherit (pkgs.lib) genAttrs;
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) nvim;
in {
  environment = {
    systemPackages = builtins.attrValues {
      inherit nvim;
      inherit (pkgs) wl-clipboard-rs;
    };

    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };

  hjem.users.sumelan = {
    xdg.mime-apps = {
      default-applications = genAttrs [
        "text/plain"
        "application/x-shellscript"
        "application/xml"
      ] (_: "nvim.desktop");
      added-associations = genAttrs [
        "text/csv"
      ] (_: "nvim.desktop");
    };
  };

  custom = {
    fileSystem = {
      persist.home.directories = [
        ".supermaven"
        ".local/share/nvim" # data directory
        ".local/state/nvim" # persistent session info
        ".local/share/supermaven"
      ];
    };
  };
}
