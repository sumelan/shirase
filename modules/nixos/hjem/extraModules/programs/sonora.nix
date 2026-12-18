{
  config,
  pkgs,
  ...
}: let
  inherit
    (pkgs.lib)
    mkEnableOption
    mkPackageOption
    mkOption
    mkIf
    ;
  cfg = config.rum.programs.sonora;
  tomlFmt = pkgs.formats.toml {};
in {
  options.rum = {
    programs.sonora = {
      enable = mkEnableOption "A native music streaming client, built with Rust and GPUI";
      package = mkPackageOption pkgs "sonora" {};
      settings = mkOption {
        inherit (tomlFmt) type;
        default = {};
      };
    };
  };

  config = mkIf cfg.enable {
    packages = [cfg.package];
    xdg.config.files = {
      "sonora/settings.toml" = {
        generator = tomlFmt.generate "settings.toml";
        value = cfg.settings;
      };
    };
  };
}
