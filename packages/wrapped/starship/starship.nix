{
  pkgs,
  functions,
  extraConfig ? {},
}: let
  inherit (pkgs.lib) recursiveUpdate;
  inherit (functions.print) wrappedConfig;

  starshipConfig = let
    cfg = import ./_config.nix {inherit pkgs;};
  in
    pkgs.writers.writeTOML "starship.toml" (recursiveUpdate cfg extraConfig);

  printCfg = wrappedConfig starshipConfig {
    name = "starship-print-config";
    lang = "toml";
  };
in
  pkgs.symlinkJoin {
    name = "starship";
    paths = [pkgs.starship];
    nativeBuildInputs = [pkgs.makeWrapper];
    passthru.starshipConfig = starshipConfig;
    postBuild = ''
      ln -s ${printCfg}/bin/starship-print-config $out/bin/starship-print-config

      wrapProgram $out/bin/starship \
        --set STARSHIP_CONFIG ${starshipConfig}
    '';
    meta = {
      mainProgram = "starship";
      description = "Wrapped starship package with helper scripts to print the config";
    };
  }
