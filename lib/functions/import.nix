{pkgs}: let
  inherit (pkgs.lib) concatMap optionals hasPrefix hasSuffix;
  inherit (builtins) readFileType attrNames readDir;
in rec {
  tree = dir: {
    imports =
      concatMap
      (name: let
        p = dir + "/${name}";
      in
        if hasPrefix "_" name
        then []
        else if (readFileType p) == "directory"
        then (tree p).imports
        else optionals (hasSuffix ".nix" name) [p])
      (attrNames (readDir dir));
  };
}
