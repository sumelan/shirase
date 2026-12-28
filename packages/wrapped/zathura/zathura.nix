{
  pkgs,
  functions,
  extraConfig ? {},
  extraMappingConfig ? {},
}: let
  inherit
    (pkgs.lib)
    isBool
    concatStringsSep
    mapAttrsToList
    recursiveUpdate
    ;
  inherit (functions.print) wrappedConfig;

  zathuraConfigDir = let
    cfg = import ./_config.nix {};
    mapping = import ./_mappings.nix {};

    formatLine = name: value: let
      formatValue = value':
        if isBool value'
        then
          if value'
          then "true"
          else "false"
        else toString value';
    in ''set ${name}	"${formatValue value}"'';

    formatMapLine = name: value: "map ${name} ${toString value}";
  in
    pkgs.writeTextFile {
      name = "zathura";
      destination = "/zathurarc";
      text = ''
        ${concatStringsSep "\n" (
          mapAttrsToList formatLine (recursiveUpdate cfg extraConfig)
          ++ mapAttrsToList formatMapLine (recursiveUpdate mapping extraMappingConfig)
        )}
      '';
    };

  printPkg = wrappedConfig (zathuraConfigDir + "/zathurarc") {
    name = "zathura-print-config";
    lang = "ini";
  };
in
  pkgs.symlinkJoin {
    name = "zathura";
    paths = [pkgs.zathura];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/zathura-print-config $out/bin/zathura-print-config

      wrapProgram $out/bin/zathura \
        --add-flags "--config-dir ${zathuraConfigDir}"
    '';
    meta = {
      mainProgram = "zathura";
      description = "Wrapped zathura package with helper scripts to print the config";
    };
  }
