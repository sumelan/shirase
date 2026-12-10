{
  inputs,
  pkgs,
  customLib,
  ...
}: let
  tomlFmt = pkgs.formats.toml {};
  inherit (customLib.niri) hotkey;
in {
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      addons = [
        inputs.sweet-ime.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
      waylandFrontend = true;
      settings = {
        inputMethod = {
          GroupOrder."0" = "Default";
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "sweetime";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "sweetime";
        };

        addons.classicui.globalSection = {
          Theme = "sakura";
          Font = "Noto Sans CJK JP 14";
          MenuFont = "Noto Sans CJK JP 14";
          TrayFont = "Noto Sans CJK JP 14";
          UseDarkTheme = false;
          UseAccentColor = false;
        };
      };
    };
  };

  hjem.users.sumelan = {
    xdg.config.files."sweet-ime/config.toml" = {
      generator = tomlFmt.generate "config.toml";
      value = {
        options = {
          always_show_suggestions = false;
          animation_speed = "fast";
          auto_low_load = true;
          calculator = true;
          candidate_accent_bar = true;
          candidate_accent_bar_width = 3;
          candidate_border_width = 1;
          candidate_corner_radius = 8;
          candidate_font_weight = "current";
          candidate_gaming_border_width = 1.8;
          candidate_number_label_style = "current";
          candidate_reading_color = "text";
          candidate_reading_size = 1;
          candidate_row_gap = 2;
          candidate_selection_corner_radius = 5;
          candidate_separator = false;
          candidate_shadow = 1;
          dates = true;
          emoji = true;
          english_katakana = true;
          english_words = true;
          gaming_mode = false;
          google_cloud = false;
          halfwidth_space = true;
          halfwidth_symbols = true;
          learning = true;
          live_conversion = true;
          live_debounce_ms = 0;
          mode_indicator = true;
          neural = true;
          private_fields = true;
          private_mode = false;
          punctuation_style = "japanese";
          shift_one_word = true;
          show_typed_input = false;
          simeji_cloud = false;
          suggestions = true;
          theme = "adwaita";
          undo_commit = true;
          update_check = false;
          window_fade = true;
        };
        settings_app = {sidebar = "full";};
        update = {
          last_check = 1796893727;
          skip = "";
        };
      };
    };
  };

  custom = {
    wayland.windowManager.niri.extraBinds = {
      "Ctrl+Space" = {
        _props.hotkey-overlay-title = hotkey {
          color = "#ca9ee6";
          name = "󰗊  Sweet IME";
          desc = "Switch input method";
        };
        spawn = ["fcitx5-remote" "-t"];
      };
    };

    fileSystem = {
      cache.home.directories = [
        ".local/share/sweet-ime"
      ];
    };
  };
}
