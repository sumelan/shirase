{
  inputs,
  pkgs,
  functions,
  extraConfig ? {},
  extraLang ? {},
  extraRuntimeInputs ? [],
}: let
  inherit (builtins) attrValues;
  inherit (pkgs.lib) recursiveUpdate;
  inherit (functions.print) wrappedConfig;

  helixConfig = let
    cfg = import ./_config.nix {};
  in
    pkgs.writers.writeTOML "helix-config" (recursiveUpdate cfg extraConfig);

  helixLanguage = let
    lang = import ./_languages.nix {};
  in
    pkgs.writers.writeTOML "helix-languages" (recursiveUpdate lang extraLang);

  runtimeEnv = let
    nib = inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in
    pkgs.buildEnv {
      name = "helix-runtime-env";
      pathsToLink = ["/bin"];
      paths =
        attrValues {
          inherit
            (pkgs)
            # Nix
            alejandra
            # Rust
            rust-analyzer
            rustfmt
            # Python
            ruff
            basedpyright
            # Yaml/json
            biome
            yaml-language-server
            vscode-json-languageserver
            ;
          inherit nib;
        }
        ++ extraRuntimeInputs;
    };

  printPkg = wrappedConfig helixConfig {
    name = "hx-print-config";
    lang = "toml";
  };
  printLangPkg = wrappedConfig helixLanguage {
    name = "hx-print-language";
    lang = "toml";
  };
in
  pkgs.symlinkJoin {
    name = "helix";
    paths = [pkgs.helix];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/hx-print-config $out/bin/hx-print-config
      ln -s ${printLangPkg}/bin/hx-print-language $out/bin/hx-print-language

      rm -f $out/bin/.hx-wrapped

      mkdir -p $out/helix

      ln -sf ${helixConfig} $out/helix/config.toml
      ln -sf ${helixLanguage} $out/helix/languages.toml

      wrapProgram $out/bin/hx \
        --prefix PATH : ${runtimeEnv}/bin \
        --set XDG_CONFIG_HOME $out
    '';
    meta = {
      mainProgram = "hx";
      description = "Wrapped Helix package with helper scripts to print the config and languages";
    };
  }
