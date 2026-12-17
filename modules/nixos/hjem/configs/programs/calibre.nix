{pkgs, ...}: {
  hjem.users.sumelan = {
    packages = [pkgs.calibre];
  };

  custom = {
    fileSystem = {
      persist.home.directories = [
        ".config/calibre"
      ];

      cache.home.directories = [
        ".cache/calibre"
        ".cache/calibre-ebook.com"
        ".local/share/calibre-dbin"
        ".local/share/calibre-ebook.com"
      ];
    };
  };
}
