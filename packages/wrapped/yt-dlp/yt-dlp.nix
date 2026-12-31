{
  pkgs,
  functions,
  extraConfig ? {},
  extraRuntimeInputs ? [],
}: let
  inherit
    (builtins)
    stringLength
    concatLists
    isBool
    attrValues
    ;
  inherit
    (pkgs.lib)
    mapAttrsToList
    toList
    remove
    concatStringsSep
    recursiveUpdate
    ;
  inherit (functions.print) wrappedConfig;

  ytdlpConfig = let
    cfg = import ./_config.nix {};

    toYtdlpConf = settings: let
      singleOption = name: value: let
        isShort = stringLength name == 1;
        prefix =
          if isShort
          then "-"
          else "--";
      in
        if isBool value
        then
          if value
          then "${prefix}${name}"
          else if isShort
          then ""
          else "--no-${name}"
        else "${prefix}${name} ${toString value}";
    in
      concatStringsSep "\n" (remove "" (concatLists (
        mapAttrsToList
        (name: value: map (singleOption name) (toList value))
        settings
      )));
  in
    pkgs.writeTextFile {
      name = "yt-dlp.conf";
      text = toYtdlpConf (recursiveUpdate cfg extraConfig);
    };

  runtimeEnv = pkgs.buildEnv {
    name = "ytdlp-runtime-env";
    pathsToLink = ["/bin"];
    paths =
      attrValues {
        inherit (pkgs) ffmpeg;
        mutagen = pkgs.python313.withPackages (ps: [ps.mutagen]);
      }
      ++ extraRuntimeInputs;
  };

  printPkg = wrappedConfig ytdlpConfig {
    name = "yt-dlp-print-config";
    lang = "ini";
  };
in
  pkgs.symlinkJoin {
    name = "yt-dlp";
    paths = [pkgs.yt-dlp];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      ln -s ${printPkg}/bin/yt-dlp-print-config $out/bin/yt-dlp-print-config

      rm -f $out/bin/.yt-dlp-wrapped

      wrapProgram $out/bin/yt-dlp \
        --add-flags "--config-location ${ytdlpConfig}" \
        --prefix PATH : ${runtimeEnv}/bin
    '';
    meta = {
      mainProgram = "yt-dlp";
      description = "Wrapped yt-dlp package with helper scripts to print the config";
    };
  }
