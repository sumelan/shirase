{pkgs}: let
  inherit (pkgs.lib) genAttrs;
in {
  imports = [
    {
      luma = ["dark" "unknown"];
      file = "skins/catppuccin-macchiato.hjson";
    }
  ];

  default_flags = "-gs";
  icon_theme = "nerdfont";
  graphics_display = "kitty";
  kitty_graphics_transmission = "chunks";
  modal = true;
  initial_mode = "command";

  special_paths =
    # only show disk usage
    genAttrs (
      ["/boot" "/persist" "/cache" "/nix/store" "/nix/var" "/home/sumelan"]
      ++ ["/backups/omen" "/backups/sakura" "/media/WD4T"]
      ++ ["~/.config" "~/.cache" "~/.local/share" "~/.local/state"]
    ) (_: {
      list = "never";
    })
    # nothing to show
    // genAttrs [
      "/bin"
      "/dev"
      "/etc"
      "/lib64"
      "/proc"
      "/root"
      "/run"
      "/srv"
      "/sys"
      "/tmp"
      "/usr"
      "/var"
    ] (_: {
      list = "never";
      sum = "never";
    });
}
