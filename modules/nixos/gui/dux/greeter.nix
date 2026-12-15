{config, ...}: {
  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = config.hjem.users.sumelan.directory;
    logs = {
      save = true;
      path = "/tmp/dms-greeter.log";
    };
  };

  custom.fileSystem = {
    cache.root.directories = [
      {
        directory = "/var/lib/dms-greeter";
        user = "dms-greeter";
        group = "dms-greeter";
      }
    ];
  };
}
