{pkgs}: {
  wrappedConfig = cfg: {
    name,
    lang ? "",
  }: let
    flags =
      if lang == ""
      then ""
      else "--lang ${lang}";
  in
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [pkgs.moor];
      text = ''
        moor ${flags} ${cfg} "$@"
      '';
    };
}
