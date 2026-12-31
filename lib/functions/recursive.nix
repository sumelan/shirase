{pkgs}: let
  inherit
    (builtins)
    mapAttrs
    isAttrs
    isList
    ;
  inherit (pkgs.lib) foldl';
in rec {
  attrs = lhs: rhs:
    lhs
    // rhs
    // (mapAttrs (
        rName: rValue: let
          lValue = lhs.${rName} or null;
        in
          if isAttrs lValue && isAttrs rValue
          then attrs lValue rValue
          else if isList lValue && isList rValue
          then lValue ++ rValue
          else rValue
      )
      rhs);

  attrsList = attrsets: foldl' attrs {} attrsets;
}
