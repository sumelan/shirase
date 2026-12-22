{
  self,
  pkgs,
}: {
  wrappedConfig = cfg: {
    name,
    lang ? "",
  }: let
    inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) moor;
    flags =
      if lang == ""
      then ""
      else "--lang ${lang}";
  in
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [moor];
      text = ''
        moor ${flags} ${cfg} "$@"
      '';
    };
}
