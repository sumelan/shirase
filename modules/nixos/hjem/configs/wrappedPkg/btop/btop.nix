{
  config,
  pkgs,
  functions,
  ...
}: let
  inherit (builtins) isBool isString;
  inherit (pkgs.lib) mkEnableOption mkOption;
  inherit (pkgs.lib.types) listOf str;
  inherit (pkgs.lib.generators) toKeyValue mkKeyValueDefault;
  inherit (functions.print) wrappedConfig;
  inherit (config.custom.programs.btop) disks;
in {
  options.custom = {
    programs.btop = {
      cudaSupport = mkEnableOption {
        description = "Enable nvidia support for btop";
      };
      rocmSupport = mkEnableOption {
        description = "Enable radeon support for btop";
      };
      # convenience option to add disks to btop
      disks = mkOption {
        type = listOf str;
        default = [];
        description = "List of disks to monitor in btop";
      };
    };
  };

  config = let
    pkg = pkgs.btop.override {
      inherit (config.custom.programs.btop) cudaSupport;
      inherit (config.custom.programs.btop) rocmSupport;
    };

    btopConfig = let
      cfg = import ./_config.nix {inherit pkgs disks;};
      toBtopConf = toKeyValue {
        mkKeyValue = mkKeyValueDefault {
          mkValueString = v:
            if isBool v
            then
              if v
              then "True"
              else "False"
            else if isString v
            then ''"${v}"''
            else toString v;
        } " = ";
      };
    in
      pkgs.writeTextFile {
        name = "wrapped-btop.conf";
        text = toBtopConf cfg;
      };
    theme = import ./_theme.nix {inherit pkgs;};
    printPkg = wrappedConfig btopConfig {
      name = "btop-print-config";
      lang = "ini";
    };
    btop = pkgs.symlinkJoin {
      name = "btop";
      paths = [pkg];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        ln -s ${printPkg}/bin/btop-print-config $out/bin/btop-print-config

        ln -s ${theme} $out/share/btop/themes/catppuccin-frappe.theme

        wrapProgram $out/bin/btop \
          --add-flags "--config ${btopConfig}" \
          --add-flags "--themes-dir $out/share/btop/themes"
      '';
      meta = {
        mainProgram = "btop";
        description = "Wrapped btop package with helper scripts to print the config";
      };
    };
  in {
    hjem.users.sumelan.packages = [btop];
  };
}
