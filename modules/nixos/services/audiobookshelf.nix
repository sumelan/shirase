{pkgs, ...}: {
  services.audiobookshelf = {
    enable = true;
    package = pkgs.audiobookshelf.override {
      ffmpeg_9-headless = pkgs.ffmpeg_9-headless.override {
        withUnfree = true; # Allow unfree dependencies (for Nvidia features notably)
      };
    };
    host = "0.0.0.0"; # "127.0.0.1" means localhost only
    port = 8234;
    openFirewall = true;
  };

  systemd.tmpfiles.settings.preservation = {
    "/var/lib/audiobookshelf".d = {
      user = "audiobookshelf";
      group = "audiobookshelf";
      mode = "0755";
    };
  };

  custom.fileSystem = {
    persist.root.directories = [
      # metadata backups
      {
        directory = "/var/lib/audiobookshelf/backups";
        user = "audiobookshelf";
        group = "audiobookshelf";
      }
    ];
    cache.root.directories = [
      {
        directory = "/var/lib/audiobookshelf/config";
        user = "audiobookshelf";
        group = "audiobookshelf";
      }
      {
        directory = "/var/lib/audiobookshelf/metadata";
        user = "audiobookshelf";
        group = "audiobookshelf";
      }
    ];
  };
}
