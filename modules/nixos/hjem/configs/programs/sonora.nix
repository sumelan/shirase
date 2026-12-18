{
  inputs,
  config,
  pkgs,
  ...
}: let
  inherit (pkgs.lib) mkDefault;
  sonoraPkg = inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  hjem.users.sumelan.rum = {
    programs.sonora = {
      enable = true;
      package = mkDefault sonoraPkg;
      settings =
        {
          # Sonora keeps only the settings that differ from their defaults here.
          # See full configuration docs: https://sonorahq.org/docs/settings
          version = "0.54.0";
        }
        // {
          # Theme, icons and the shape of the interface
          appearance = {
            icons = "solar";
            page_width = "wide";
            theme = "catppuccin/frappe";
          };
          # The Discord status
          discord = {
            badge = "provider";
            presence = true;
            show_paused = true;
            sonora_button = false;
          };
          # The equalizer. Its profiles are files in the equalizer folder beside this one
          equalizer = {enabled = true;};
          # Language, the first screen and how Sonora sits on the desktop
          general = {font = config.custom.fonts.regular;};
          # Local folders, offline mode and the tracks kept after they play
          library = {
            folders = ["/home/sumelan/Music"];
          };
          # Where lyrics come from and how they show
          lyrics = {
            priority = [
              "Local"
              "Subsonic"
              "Spotify"
              "YouTube Music"
              "Apple Music"
              "Musixmatch"
              "LrcLib"
              "Kugou"
              "NetEase"
            ];
            sources = [
              "Apple Music"
              "Jellyfin"
              "Local"
              "LrcLib"
              "Musixmatch"
              "Plex"
              "Spotify"
              "Subsonic"
              "YouTube Music"
            ];
          };
          # How tracks play
          playback = {
            normalisation = true;
            skip_ai_music = true;
          };
          # The player bar
          player_bar = {
            island = "fits";
            layout = "centered";
          };
          # The visualizer
          visualizer = {style = "both";};
        };
    };
  };

  custom.fileSystem = {
    cache.home.directories = [
      ".cache/sonora"
      ".local/share/sonora"
      ".local/state/sonora"
    ];
  };
}
