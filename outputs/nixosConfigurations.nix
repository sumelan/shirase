{
  self,
  inputs,
  ...
}: let
  linux = mkNixos "x86_64-linux" "nixos";

  mkNixos = system: cls: hostname: {
    modules ? [],
  }: let
    customLib = import ../lib/custom/custom.nix {};
    functions = import ../lib/functions/functions.nix {inherit pkgs;};
    inherit (functions.import) tree;

    pkgs = import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [
        (_final: prev: {
          # TODO: remove once python314.doc builds upstream
          # only changes passthru, so Python itself isn't rebuilt
          python314 = prev.python314.overrideAttrs (old: {
            passthru =
              old.passthru
              // {
                doc = old.passthru.doc.overrideAttrs (doc: {
                  postPatch =
                    (doc.postPatch or "")
                    + ''
                      substituteInPlace Doc/conf.py \
                        --replace-fail '"tools/static/search_scorer.js"' '"Doc/tools/static/search_scorer.js"'
                    '';
                });
              };
          });
        })
      ];
    };

    specialArgs = {
      inherit self inputs customLib functions;
    };

    inputModules = let
      mkModules = {
        name,
        modules ? "nixosModules",
        opt ? "default",
      }:
        inputs.${name}.${modules}.${opt};
    in [
      (mkModules {name = "hjem";})
      (mkModules {name = "nix-secrets";})
      (mkModules {name = "preservation";})
      (mkModules {name = "inshellah";})
      (mkModules {name = "niri-nix";})
      (mkModules {name = "dux-plugin-registry";})
      (mkModules {
        name = "nix-index-database";
        opt = "nix-index";
      })
    ];
  in
    inputs.nixpkgs.lib.nixosSystem {
      inherit pkgs specialArgs;
      modules =
        inputModules
        ++ [
          (tree ../hosts/${hostname})
          (tree ../users/root)
          (tree ../users/sumelan)
          ../modules/nixos/base.nix
          {networking.hostName = hostname;}
        ]
        ++ modules;
    };
in {
  acer = linux "acer" {
    modules = [
      ../modules/nixos/laptop.nix
      ../modules/nixos/intel.nix
    ];
  };

  minibookx = linux "minibookx" {
    modules = [
      ../modules/nixos/laptop.nix
      ../modules/nixos/intel.nix
    ];
  };

  sakura = linux "sakura" {
    modules = [
      ../modules/nixos/amd.nix
      ../modules/nixos/server.nix
    ];
  };

  omen = linux "omen" {
    modules = [
      ../modules/nixos/desktop.nix
      ../modules/nixos/nvidia.nix
    ];
  };
}
