_: {
  programs.kdeconnect = {
    enable = true;
  };

  custom = {
    wayland.windowManager.niri.extraWindow-rule = [
      {
        match = [
          {_props.app-id._raw = ''r#"^org.kde.kdeconnect.\w{3}$"#'';}
        ];
        default-column-width._children = [
          {proportion = 0.450000;}
        ];
        default-window-height._children = [
          {proportion = 0.450000;}
        ];
        open-floating = true;
      }
    ];

    fileSystem = {
      persist.home.directories = [
        ".config/kdeconnect"
      ];
      cache.home.directories = [
        ".cache/kdeconnect.app"
        ".cache/kdeconnect.daemon"
        ".cache/kdeconnect.sms"
      ];
    };
  };
}
