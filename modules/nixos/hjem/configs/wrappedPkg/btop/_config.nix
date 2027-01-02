{
  pkgs,
  disks,
}: let
  inherit (pkgs.lib) concatStringsSep;
in {
  color_theme = "catppuccin-frappe";
  theme_background = false;
  cpu_single_graph = true;
  # base_10_sizes = true;
  show_gpu_info = "Off"; # don't show gpu info in cpu box
  show_disks = true;
  show_swap = true;
  swap_disk = false;
  use_fstab = false;
  only_physical = false;
  zfs_arc_cached = true;
  shown_boxes = "cpu mem net proc gpu0";
  gpu_mirror_graph = false;

  disks_filter = concatStringsSep " " (
    [
      "/boot"
      "/cache"
      "/persist"
    ]
    ++ disks
  );
}
