{
  config,
  pkgs,
  ...
}: let
  inherit (builtins) attrValues;
  inherit (pkgs.lib) mkOption;
  inherit (pkgs.lib.types) str listOf package;
in {
  options.custom = {
    fonts = {
      regular = mkOption {
        type = str;
        default = "Montserrat";
        description = "The font to use for regular text";
      };
      monospace = mkOption {
        type = str;
        default = "0xProto Nerd Font";
        description = "The font to use for monospace text";
      };
      packages = mkOption {
        type = listOf package;
        description = "The packages to install for the fonts";
      };
    };
  };

  config = {
    # setup fonts
    fonts = {
      enableDefaultPackages = true;
      inherit (config.custom.fonts) packages;
    };

    custom.fonts.packages = attrValues {
      inherit
        (pkgs)
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        ;
      monospace = pkgs.nerd-fonts._0xproto;
    };
  };
}
