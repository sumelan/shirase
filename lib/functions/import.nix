{pkgs}: let
  inherit (pkgs.lib) concatMap optionals hasPrefix hasSuffix;
in rec {
  tree = dir: {
    imports =
      concatMap
      (name: let
        p = dir + "/${name}";
      in
        if hasPrefix "_" name
        then []
        else if (builtins.readFileType p) == "directory"
        then (tree p).imports
        else optionals (hasSuffix ".nix" name) [p])
      (builtins.attrNames (builtins.readDir dir));
  };
}
