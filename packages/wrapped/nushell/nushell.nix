{
  self,
  inputs,
  pkgs,
  functions,
  extraAliases ? {},
  extraRawConfig ?
  # nu
  "",
  extraRawEnv ?
  # nu
  "",
  extraRuntimeInputs ? [],
}: let
  inherit
    (pkgs.lib)
    mapAttrsToList
    concatStringsSep
    getExe
    ;
  inherit (functions.print) wrappedConfig;
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}.starship) starshipConfig;

  nuConfig = let
    cfg = builtins.readFile ./config.nu;
    def = (builtins.readFile ./def.nu) + (builtins.readFile ./tack.nu);
    starship = builtins.readFile ./starship.nu;

    shellAliases = import ./_aliases.nix {};
    mergedAliases = shellAliases.basic // shellAliases.extra // shellAliases.nu // extraAliases;
    aliases =
      # nu
      ''
        # ── Aliases ──────────────────────────────────────────────────────────────────────
      ''
      + concatStringsSep "\n" (mapAttrsToList (k: v: "alias ${k} = ${v}") mergedAliases)
      + ''

      '';

    nix-your-shell =
      # nu
      ''
        # ── nix-your-shell ──────────────────────────────────────────────────────────────────────
        source ${
          pkgs.runCommand "nix-your-shell-nushell-config.nu" {} ''
            ${getExe pkgs.nix-your-shell} --nom nu >> "$out"
          ''
        }

      '';
  in
    pkgs.writeText "nu-config" (
      cfg
      + def
      + starship
      + nix-your-shell
      + aliases
      + extraRawConfig
    );

  nuEnvConfig = let
    env = {
      STARSHIP_CONFIG = starshipConfig;
    };

    envAttrs =
      (concatStringsSep "\n" (
        mapAttrsToList (k: v: "$env.${k} = ${builtins.toJSON v}") env
      ))
      + "\n";

    zoxide =
      # nu
      ''
        source ${
          pkgs.runCommand "zoxide.nu" {} ''
            ${getExe pkgs.zoxide} init nushell >> "$out"
          ''
        }
      '';

    broot =
      # nu
      ''
        source ${
          pkgs.runCommand "br.nu" {} ''
            # broot >= 1.51 exports `main` instead of `br`.
            # Rename back to `br` to keep `source` working.
            ${getExe pkgs.broot} --print-shell-function nushell \
            | sed 's/export def --env main/export def --env br/' > $out
          ''
        }
      '';
  in
    pkgs.writeText "nu-env-config" (envAttrs + zoxide + broot + extraRawEnv);

  runtimeEnv = let
    inherit
      (self.packages.${pkgs.stdenv.hostPlatform.system})
      bat
      broot
      eza
      just
      moor
      ns
      ripgrep
      starship
      yt-dlp
      ;
    comview = inputs.comview.packages.${pkgs.stdenv.hostPlatform.system}.default;
    inshellah = inputs.inshellah.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in
    pkgs.buildEnv {
      name = "nushell-runtime-env";
      pathsToLink = ["/bin"];
      paths =
        builtins.attrValues {
          inherit
            (pkgs)
            # Shell
            direnv
            nix-direnv
            # Command Line
            bonk # mkdir and touch in one
            dysk # better disk info
            ets # add timestamp to beginning of each line
            fd # better find
            fx # terminal json viewer and processor
            fzf
            hl-log-viewer
            procs # better ps
            sd # better sed
            ugrep # grep, with boolean query patterns, e.g. ug --files -e "A" --and "B"
            # Git
            git
            lazygit
            ;
          inherit (pkgs.lib.hiPrio pkgs) procps;
          inherit
            bat
            broot
            eza
            just
            moor
            ns
            ripgrep
            starship
            yt-dlp
            comview
            inshellah
            ;
        }
        ++ extraRuntimeInputs;
    };

  printPkg = wrappedConfig nuConfig {
    name = "nu-print-config";
    lang = "nu";
  };

  printEnvPkg = wrappedConfig nuEnvConfig {
    name = "nu-print-env";
    lang = "nu";
  };
in
  pkgs.symlinkJoin {
    name = "nu";
    paths = [pkgs.nushell];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/nu-print-config $out/bin/nu-print-config
      ln -s ${printEnvPkg}/bin/nu-print-env $out/bin/nu-print-env

      check=$($out/bin/nu -c "nu-check --debug ${nuConfig}")
      if ''${check}; then
        echo "✓ config is valid"
      else
        exit 1
      fi

      wrapProgram $out/bin/nu \
        --add-flags "--config ${nuConfig}" \
        --add-flags "--env-config ${nuEnvConfig}" \
        --prefix PATH : ${runtimeEnv}/bin
    '';
    passthru.shellPath = "/bin/nu";
    meta = {
      mainProgram = "nu";
      description = "Wrapped nushell package with helper scripts to print the config and env";
    };
  }
