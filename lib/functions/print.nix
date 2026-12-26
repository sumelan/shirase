{pkgs}: {
  wrappedConfig = cfg: {
    name,
    lang ? "",
  }: let
    flags =
      if lang == ""
      then ""
      else "--lang ${lang}";

    moor = pkgs.symlinkJoin {
      name = "moor";
      paths = [pkgs.moor];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/moor \
          --set MOOR '--statusbar=bold --style=catppuccin-frappe'
      '';
      meta = {
        mainProgram = "moor";
        description = "Wrapped moor package";
      };
    };
  in
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [moor];
      text = ''
        moor ${flags} ${cfg} "$@"
      '';
    };
}
