{pkgs, ...}: let
  inherit (builtins) attrValues;
in {
  nixpkgs.overlays = [
    (_final: prev: {
      inherit
        (prev.lixPackageSets.latest)
        nix-eval-jobs
        nix-fast-build
        colmena
        ;
    })
  ];

  environment.systemPackages = attrValues {
    inherit
      (pkgs)
      nix-init
      nix-output-monitor
      nix-tree
      nix-update
      nixpkgs-review
      ;
  };

  # `pkgs.nixVersions.latest` or `pkgs.lixPackageSets.latest.lix`
  # lix has better Error messages
  nix.package = pkgs.lixPackageSets.latest.lix;

  custom.fileSystem = {
    cache.home.directories = [
      ".cache/nix-search-tv"
      ".cache/nixpkgs-review"
    ];
  };
}
