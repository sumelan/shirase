_: {
  # ssh settings
  services.openssh = {
    enable = true;
    settings = {
      # WARN: disable password auth for better security
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # keyring settings
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;

  security = {
    # sudo and run0
    sudo.enable = false;
    run0 = {
      enable = true;
      sudo-shim.enable = true;
      persistentAuth = {
        enable = true;
        enableRemote = true;
      };
    };

    # polkit
    polkit = {
      enable = true;
      settings.Polkitd.ExpirationSeconds = 60;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id == "org.freedesktop.policykit.exec"
              || action.id.indexOf("org.freedesktop.systemd1.") == 0) {
            return polkit.Result.AUTH_ADMIN_KEEP;
          }
        });
      '';
      enablePkexecWrapper = true;
    };
  };

  # gnuupg
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # WARN: Some programs need SUID wrappers,
  # can be configured further or are started in user sessions.
  environment.variables = {
    GNUPGHOME = "/home/sumelan/.local/share/.gnupg";
  };
}
