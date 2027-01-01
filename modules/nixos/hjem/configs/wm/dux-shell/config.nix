{config, ...}: {
  hjem.users.sumelan.rum = {
    programs.dux-shell.settings = {
      acLockTimeout = 300;
      acMonitorTimeout = 0;
      acPostLockMonitorTimeout = 600;
      acSuspendTimeout = 1200;
      appDrawerSectionViewModes = {apps = "list";};
      avatarRing = "secondary";
      # bar configuration here
      barElevationEnabled = false;
      batteryNotifyLow = true;
      blurBorderEnabled = true;
      blurBorderOpacity = 0.35;
      blurBorderSeeded = true;
      blurEnabled = true;
      blurLayerOutlineOpacity = 0;
      blurStrength = 0;
      blurWallpaperOnOverview = false;
      blurredWallpaperLayer = true;
      builtInPluginSettings = {
        dms_clipboard_search = {trigger = "cb";};
        dms_power = {trigger = "pw";};
        dms_qr_generator = {trigger = "qrg";};
        dms_settings_search = {trigger = "?";};
      };
      centeringMode = "index";
      clipboardEnterToPaste = false;
      compositorAnimationPreset = "dms";
      configVersion = 52;
      connectedFrameBarStyleBackups = {};
      controlCenterColumns = 8;
      # controlCenterWidgets
      currentThemeCategory = "registry";
      currentThemeName = "custom";
      customThemeFile = "/home/sumelan/.config/dms/themes/catppuccin/theme.json";
      dankLauncherV2Size = "compact";
      dashOptions = {
        media = {
          animatedArt = true;
        };
      };
      dashTabs = [
        {
          enabled = true;
          id = "overview";
        }
        {
          enabled = true;
          id = "media";
        }
        {
          enabled = true;
          id = "wallpaper";
        }
        {
          enabled = true;
          id = "weather";
        }
        {
          enabled = false;
          id = "wellbeing";
        }
        {
          enabled = false;
          id = "notifications";
        }
      ];
      density = "comfortable";
      displayFontFamily = config.custom.fonts.regular;
      dmsWindowsFloatingSeeded = ["niri"];
      # dockConfigs
      floatingWindowSyncGlobal = true;
      floatingWindowTitleBars = false;
      focusRingEnabled = true;
      fontFamily = config.custom.fonts.regular;
      foregroundLayerTransparency = 0.60;
      frameCloseGaps = true;
      frameEnabled = false;
      frameLauncherArcExtender = false;
      frameLauncherEdgeHover = false;
      frameMode = "connected";
      frameShowOnOverview = true;
      # gteeter configuration here
      hostSurfaceColor = "default";
      interfaceStyle = "expressive";
      launcherStyle = "full";
      lockBeforeSuspend = true;
      lockPamExternallyManaged = true;
      lockScreenFontFamily = config.custom.fonts.regular;
      lockScreenPowerOffMonitorsOnLock = false;
      # lock configuration here
      mediaExcludePlayers = [
        "helium"
        "Jellyfin Desktop"
        "org.kde.kdeconnect.app"
      ];
      monoFontFamily = config.custom.fonts.monospace;
      niriLayoutBorderSize = -1;
      niriLayoutGapsOverride = -2;
      niriLayoutTransparentBackdrop = true;
      niriOverviewLauncherStyle = "spotlight";
      notificationFocusedMonitor = false;
      notificationOverlayEnabled = false;
      popupTransparency = 0.50;
      powerMenuGridLayout = false;
      radiusMode = "scale";
      radiusStrength = 50;
      registryThemeVariants = {
        catppuccin = {
          dark = {
            accent = "pink";
            flavor = "frappe";
          };
        };
      };
      screenshotAnnotate = true;
      soundLogin = false;
      soundNewNotification = true;
      springBounce = 1;
      systemTrayIconTintMode = "none";
      textRenderQuality = 0;
      textRenderType = 0;
      useAutoLocation = true;
    };
  };
}
