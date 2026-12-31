{
  pkgs,
  functions,
  extraConfig ? {},
  extraVerbs ? [],
  extraRuntimeInputs ? [],
}: let
  inherit (builtins) attrValues;
  inherit (pkgs.lib) getExe recursiveUpdate;
  inherit (functions.recursive) attrsList;
  inherit (functions.print) wrappedConfig;

  brootConfig = let
    jsonFmt = pkgs.formats.json {};

    cfg = attrsList [
      (import ./_config.nix {inherit pkgs;})
      (import ./_verbs.nix {inherit extraVerbs;})
    ];

    toBrootConfig = pkgs.symlinkJoin {
      name = "toBrootConfig";
      paths = [
        # Copy all files under /resources/default-conf
        "${pkgs.broot.src}/resources/default-conf"
        # Dummy file to prevent broot from trying to reinstall itself
        (pkgs.writeTextDir "launcher/installed-v1" "")
      ];
      postBuild = ''
        rm $out/conf.hjson

        ${getExe pkgs.hjson-go} \
          ${jsonFmt.generate "broot-config.json" (recursiveUpdate cfg extraConfig)} \
            > $out/conf.hjson
      '';
    };
  in
    toBrootConfig + "/conf.hjson";

  runtimeEnv = pkgs.buildEnv {
    name = "broot-runtime-env";
    pathsToLink = ["/bin"];
    paths =
      attrValues {
        inherit
          (pkgs)
          direnv
          ripdrag
          unar
          ;
      }
      ++ extraRuntimeInputs;
  };

  printPkg = wrappedConfig brootConfig {
    name = "broot-print-config";
  };
in
  pkgs.symlinkJoin {
    name = "broot";
    paths = [pkgs.broot];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/broot-print-config $out/bin/broot-print-config

      rm -f $out/bin/.broot-wrapped

      wrapProgram $out/bin/broot \
        --add-flags "--conf ${brootConfig}" \
        --prefix PATH : ${runtimeEnv}/bin \
        --set TERM_PROGRAM ghostty
    '';
    meta = {
      mainProgram = "broot";
      description = "Wrapped broot package with helper scripts to print the config";
    };
  }
