{
  self,
  inputs,
  pkgs,
  functions,
  extraAliases ? {},
  extraRawConfig ? "",
  extraRawEnv ? "",
  extraRuntimeInputs ? [],
}: let
  inherit
    (builtins)
    readFile
    toJSON
    attrValues
    ;
  inherit
    (pkgs.lib)
    mapAttrsToList
    concatStringsSep
    getExe
    ;
  inherit (functions.print) wrappedConfig;
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}.starship) starshipConfig;

  nuConfig = let
    cfg = baseConfig + def + starship;
    aliases =
      # nu
      ''
        # ── Aliases ──────────────────────────────────────────────────────────────────────
        ${concatStringsSep "\n" (
          mapAttrsToList (k: v: "alias ${k} = ${v}") mergedAliases
        )}

      '';
    apps = broot + nix-your-shell + zoxide;
    auto-complete =
      # nu
      ''
        # ── auto-complete ──────────────────────────────────────────────────────────────────────
        use ${inputs.nu-autocomplete}/nu-autocomplete
        nu-autocomplete enable --trigger space --accept-keys [alt+l]

      '';

    baseConfig = readFile ./config.nu;
    def = (readFile ./def.nu) + (readFile ./tack.nu);
    starship = readFile ./starship.nu;

    shellAliases = import ./_aliases.nix {};
    mergedAliases = shellAliases.basic // shellAliases.extra // shellAliases.nu // extraAliases;

    broot =
      # nu
      ''
        # ── broot ──────────────────────────────────────────────────────────────────────
        source ${
          pkgs.runCommand "br.nu" {} ''
            # broot >= 1.51 exports `main` instead of `br`.
            # Rename back to `br` to keep `source` working.
            ${getExe pkgs.broot} --print-shell-function nushell \
            | sed 's/export def --env main/export def --env br/' > $out
          ''
        }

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
    zoxide =
      # nu
      ''
        # ── zoxide ──────────────────────────────────────────────────────────────────────
        source ${
          pkgs.runCommand "zoxide.nu" {} ''
            ${getExe pkgs.zoxide} init nushell >> "$out"
          ''
        }

      '';
  in
    pkgs.writeText "nu-config" (
      cfg + apps + auto-complete + aliases + extraRawConfig
    );

  nuEnvConfig = let
    env = {
      STARSHIP_CONFIG = starshipConfig;
    };

    envAttrs =
      (concatStringsSep "\n" (
        mapAttrsToList (k: v: "$env.${k} = ${toJSON v}") env
      ))
      + "\n";
  in
    pkgs.writeText "nu-env-config" (
      envAttrs + extraRawEnv
    );

  runtimeEnv = let
    inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) comview;
    inshellah = inputs.inshellah.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in
    pkgs.buildEnv {
      name = "nushell-runtime-env";
      pathsToLink = ["/bin"];
      paths =
        attrValues {
          inherit
            (pkgs)
            # direnv
            direnv
            nix-direnv
            # Command Line
            bonk # mkdir and touch in one
            fzf
            dysk # better disk info
            ets # add timestamp to beginning of each line
            fd # better find
            fx # terminal json viewer and processor
            hl-log-viewer
            sd # better sed
            ugrep # grep, with boolean query patterns, e.g. ug --files -e "A" --and "B"
            # Git
            git
            lazygit
            ;
          inherit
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
    name = "nushell";
    paths = [pkgs.nushell];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/nu-print-config $out/bin/nu-print-config
      ln -s ${printEnvPkg}/bin/nu-print-env $out/bin/nu-print-env

      cfgCheck=$($out/bin/nu -c "nu-check --debug ${nuConfig}")
      if ''${cfgCheck}; then
        echo "✓ nu-config is valid"
      else
        exit 1
      fi

      envCheck=$($out/bin/nu -c "nu-check --debug ${nuEnvConfig}")
      if ''${envCheck}; then
        echo "✓ nu-env-config is valid"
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
