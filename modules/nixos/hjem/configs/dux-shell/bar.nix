_: {
  hjem.users.sumelan.rum = {
    programs.dux-shell.settings = {
      barConfigs = [
        {
          autoHide = false;
          autoHideDelay = 250;
          barInsetPadding = -1;
          batteryColorMode = "level";
          borderColor = "surfaceText";
          borderEnabled = false;
          borderOpacity = 1;
          borderThickness = 1;
          bottomGap = 0;
          centerWidgets = [];
          clickActionFollowMouse = false;
          dot = false;
          enabled = true;
          followInterfaceStyle = true;
          fontScale = 1;
          gothCornerRadiusOverride = false;
          gothCornerRadiusValue = 12;
          gothCornersEnabled = false;
          hideOnLastDisplay = false;
          hoverPopouts = false;
          iconScale = 1;
          id = "default";
          innerPadding = 2;
          island = true;
          islandActivityColors = false;
          islandAlongOffset = 0;
          islandBatteryStyle = "duo";
          islandCompactThickness = 38;
          islandDashTabs = false;
          islandExpandedOpacity = -1;
          islandFloating = true;
          islandFreeEdgeMargin = 25;
          islandHighContrast = false;
          islandHomeCompactTight = false;
          islandHomeLayout = [
            {
              enabled = true;
              id = "weather";
            }
            {
              enabled = true;
              id = "clock";
            }
            {
              enabled = true;
              id = "privacy";
            }
            {
              enabled = true;
              id = "notifications";
            }
            {
              enabled = true;
              id = "status";
            }
            {
              enabled = false;
              id = "workspaces";
            }
            {
              enabled = false;
              id = "media";
            }
            {
              enabled = false;
              id = "volume";
            }
            {
              enabled = false;
              id = "brightness";
            }
            {
              enabled = false;
              id = "tray";
            }
          ];
          islandHomeStatusContent = "battery";
          islandMediaAutoSwitch = true;
          islandMediaClockVisible = false;
          islandMediaControls = true;
          islandMediaLyrics = true;
          islandMediaScrollLyrics = true;
          islandNotch = false;
          islandNotificationPopups = true;
          islandOuterGap = 4;
          islandPalette = "default";
          islandPillShape = true;
          islandPlacement = "free";
          islandReserveThickness = 40;
          islandRouteClipboard = "follow";
          islandRouteControlCenter = "follow";
          islandRouteDash = "island";
          islandRouteLauncher = "follow";
          islandRouteMedia = "island";
          islandRouteNotificationCenter = "follow";
          islandRoutePowerMenu = "follow";
          islandRouteWallpaper = "island";
          islandRouteWeather = "island";
          islandSatelliteGap = 12;
          islandSatellitePosition = "edges";
          islandSatellitesEnabled = false;
          islandSystemOsd = false;
          islandUseOverlayLayer = true;
          islandWidgetStash = {
            entry = {
              enabled = true;
              id = "island";
              islandBatteryStyle = "duo";
              islandHomeClockDisplay = "both";
              islandHomeCompactTight = false;
              islandHomeLayout = [
                {
                  enabled = true;
                  id = "weather";
                }
                {
                  enabled = true;
                  id = "clock";
                }
                {
                  enabled = true;
                  id = "privacy";
                }
                {
                  enabled = true;
                  id = "status";
                }
                {
                  enabled = true;
                  id = "notifications";
                }
                {
                  enabled = false;
                  id = "workspaces";
                }
                {
                  enabled = false;
                  id = "media";
                }
                {
                  enabled = false;
                  id = "volume";
                }
                {
                  enabled = false;
                  id = "brightness";
                }
                {
                  enabled = false;
                  id = "tray";
                }
              ];
              islandHomeStatusContent = "battery";
              islandInteractionMode = "click";
              islandRouteMedia = "island";
            };
            index = 0;
            sectionId = "center";
          };
          leftWidgets = [];
          maximizeWidgetIcons = false;
          maximizeWidgetText = false;
          name = "Main Bar";
          noBackground = false;
          openOnOverview = true;
          popupGapsAuto = true;
          popupGapsManual = 4;
          position = 0;
          rightWidgets = [];
          screenPreferences = ["all"];
          showOnLastDisplay = false;
          spacing = 4;
          squareCorners = false;
          transparency = 1;
          visible = true;
          widgetFollowInterfaceStyle = true;
          widgetPadding = 8;
          widgetStyle = "flat";
          widgetTransparency = 1;
        }
        {
          autoHide = false;
          autoHideDelay = 250;
          borderColor = "surfaceText";
          borderEnabled = false;
          borderOpacity = 1;
          borderThickness = 1;
          bottomGap = 0;
          centerWidgets = [
            "music"
            "clock"
            "weather"
          ];
          dot = true;
          enabled = false;
          followInterfaceStyle = false;
          fontScale = 1;
          gothCornerRadiusOverride = false;
          gothCornerRadiusValue = 12;
          gothCornersEnabled = false;
          id = "dot1793361430738";
          innerPadding = 4;
          leftWidgets = [
            "launcherButton"
            "workspaceSwitcher"
            "focusedWindow"
          ];
          name = "Dot";
          noBackground = false;
          openOnOverview = true;
          popupGapsAuto = true;
          popupGapsManual = 4;
          position = 0;
          rightWidgets = [
            "systemTray"
            "clipboard"
            {
              enabled = true;
              id = "sysmon";
              metrics = [
                {
                  device = "cpu";
                  vals = ["usage"];
                }
              ];
              popout = "processes";
            }
            {
              enabled = true;
              id = "sysmon";
              metrics = [
                {
                  device = "memory";
                  vals = ["used"];
                }
              ];
              popout = "processes";
            }
            "notificationButton"
            "battery"
            "controlCenterButton"
          ];
          screenPreferences = ["all"];
          showOnLastDisplay = true;
          spacing = 4;
          squareCorners = false;
          transparency = 1;
          visible = true;
          widgetFollowInterfaceStyle = true;
          widgetPadding = 8;
          widgetTransparency = 1;
        }
        {
          attachToScreenEdge = true;
          autoHide = false;
          autoHideDelay = 250;
          barLengthMode = "fit";
          borderColor = "surfaceText";
          borderEnabled = false;
          borderOpacity = 1;
          borderThickness = 1;
          bottomGap = -50;
          centerOverflowMode = "auto";
          centerWidgets = [
            {
              enabled = true;
              id = "quickCapture";
            }
            {
              background = false;
              enabled = true;
              id = "workspaceSwitcher";
              showOccupiedWorkspacesOnly = true;
              showWorkspaceApps = false;
              showWorkspaceIndex = false;
              showWorkspaceName = false;
              showWorkspacePadding = false;
              workspaceFollowFocus = false;
              workspaceIndicatorCompact = false;
              workspaceIndicatorRoundness = -1;
              workspaceIndicatorStyle = "lines";
            }
            {
              enabled = true;
              id = "dankKDEConnect";
            }
          ];
          clickActionFollowMouse = false;
          dot = false;
          enabled = true;
          followInterfaceStyle = true;
          fontScale = 1;
          gothCornerRadiusOverride = false;
          gothCornerRadiusValue = 12;
          gothCornersEnabled = true;
          hideOnLastDisplay = false;
          hoverPopouts = false;
          id = "bar1793415316606";
          innerPadding = 4;
          leftWidgets = [];
          maximizeDetection = false;
          name = "Side Bar";
          noBackground = false;
          openOnOverview = true;
          popupGapsAuto = true;
          popupGapsManual = 4;
          position = 2;
          rightWidgets = [];
          screenPreferences = ["all"];
          shadowIntensity = 0;
          showOnLastDisplay = true;
          spacing = 4;
          squareCorners = false;
          transparency = 1;
          useOverlayLayer = false;
          visible = true;
          widgetFollowInterfaceStyle = true;
          widgetPadding = 8;
          widgetStyle = "pills";
          widgetTransparency = 1;
        }
      ];
    };
  };
}
