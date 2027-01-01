{
  self,
  config,
  pkgs,
  ...
}: let
  inherit
    (pkgs.lib)
    isString
    sort
    concatStringsSep
    optionalString
    mapAttrs
    mapAttrsToList
    ;
  dotfile = "/persist/home/sumelan/Projects/shirase";
in {
  # nix lang / nixpkgs
  environment.variables = {
    TACK_DIR = "${dotfile}/.tack";
  };

  programs = {
    # flake-like toml nix pins, lazily fetched and transformed
    tack = {
      enable = true;
      # tack reading `access-tokens` from nix.conf when comparing forge revisions.
      # off by default: it widens which credentials tack may replay to a forge beyond the ones in the environment
      nixConfTokens = true;
    };

    # wrapping comma with nix-index-database and put it in the PATH
    nix-index-database.comma.enable = true;

    # run unpatched binaries on nixos
    nix-ld.enable = true;

    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--optimise --keep-since 7d";
      };
      flake = dotfile;
    };
  };

  nix = let
    fromTack = import (self + "/.tack") {};
    flakeInputs =
      # remove unknown inputs tack bring to
      removeAttrs fromTack ["__functor" "_meta" "_patched"]
      # remove non-flake inputs
      |> mapAttrs (_: inputs:
        if isString inputs
        then {outPath = inputs;}
        else inputs);
    nix-path = mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
    registry = mapAttrs (_: flake: {inherit flake;}) flakeInputs;
  in {
    # disable channel because i use flake's input as source
    # also make flake registry and nix path match flake input
    # without doing above, `nix run nixpkgs#fastfetch` would come from the channel and not your flake
    channel.enable = false;

    registry =
      registry
      // {
        n = registry.nixpkgs;
        master = {
          from = {
            type = "indirect";
            id = "nixpkgs-master";
          };
          to = {
            type = "github";
            owner = "NixOS";
            repo = "nixpkgs";
          };
        };
        # for nix flake init
        templates = {
          from = {
            id = "templates";
            type = "indirect";
          };
          to = {
            type = "github";
            owner = "NixOS";
            repo = "templates";
          };
        };
      };

    extraOptions = optionalString config.security.nix-secrets.enable ''
      !include ${config.security.nix-secrets.templates."access-tokens.conf".path}
    '';

    settings = {
      warn-dirty = false;
      inherit nix-path; # need for `nix-shell -p` to work

      # re-evaluate on every rebuild instead of "cached failure of attribute" error
      # eval-cache = false;

      # define everything explicitly
      flake-registry = "";

      # removes ~/.nix-profile and ~/.nix-defexpr
      use-xdg-base-directories = true;

      # use flakes
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operator" # lix
      ];
    };
  };

  # never going to read html docs locally
  documentation = {
    enable = true;
    doc.enable = true;
    man = {
      enable = true;
      cache.enable = true;
    };
    dev.enable = false;
  };

  # execute shebangs that assume hardcoded shell paths
  services.envfs.enable = true;

  system = {
    # better nixos generation label
    # https://reddit.com/r/NixOS/comments/16t2njf/small_trick_for_people_using_nixos_with_flakes/k2d0sxx/
    nixos.label = concatStringsSep "-" (
      (sort (x: y: x < y) config.system.nixos.tags)
      ++ ["${config.system.nixos.version}.${self.sourceInfo.shortRev or "dirty"}"]
    );

    # make a symlink of flake within the generation
    # (e.g. /run/current-system/src)
    systemBuilderCommands = "ln -s ${self.sourceInfo.outPath} $out/src";
  };

  systemd.tmpfiles.rules = [
    # cleanup nixpkgs-review cache on boot
    "D! /home/sumelan/.cache/nixpkgs-review 1775 sumelan users 5d"
    # cleanup channels so nix stops complaining
    "D! /nix/var/nix/profiles/per-user/root 1775 root root 1d"
  ];

  custom.fileSystem = {
    cache = {
      root.directories = [
        "/var/cache/man/nixos-mandb"
        "/var/cache/man/nixos-manpages"
      ];

      home.directories = [
        ".cache/nix-index"
        ".cache/nix"
      ];
    };
  };
}
