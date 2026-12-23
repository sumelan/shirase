{pkgs, ...}: {
  environment = {
    systemPackages = builtins.attrValues {
      inherit
        (pkgs)
        curl
        gzip
        htop
        jq
        killall
        trash-cli
        xdg-utils
        ;
    };

    variables = {
      PAGER = "moor";
      SYSTEMD_PAGER = "moor";
      SYSTEMD_PAGERSECURE = "1";
      MANPAGER = ''moor'';
      EDITOR = "nvim";
      VISUAL = "nvim";
      NIXPKGS_ALLOW_UNFREE = "1";
    };
  };
}
