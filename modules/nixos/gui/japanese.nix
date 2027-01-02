{
  inputs,
  pkgs,
  customLib,
  ...
}: let
  inherit (customLib.niri) hotkey;
  sweet-ime = inputs.sweet-ime.packages.${pkgs.stdenv.hostPlatform.system}.default;
  tomlFmt = pkgs.formats.toml {};
in {
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      addons = [sweet-ime];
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
          app_icon_style = "default";
          auto_commit_punctuation = false;
          auto_commit_symbols = [
            "comma"
            "period"
            "open_corner"
            "close_corner"
            "open_paren"
            "close_paren"
          ];
          auto_low_load = true;
          calculator = false;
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
          candidate_segment_preview = false;
          candidate_selection_corner_radius = 5;
          candidate_separator = false;
          candidate_shadow = 1;
          dates = false;
          emoji = false;
          english_katakana = true;
          english_words = true;
          gaming_mode = false;
          google_cloud = false;
          halfwidth_space = true;
          halfwidth_symbols = true;
          learning = true;
          live_conversion = true;
          live_debounce_ms = 0;
          mode_icon_style = "current";
          mode_indicator = true;
          neural = true;
          numpad_direct = false;
          private_fields = true;
          private_mode = false;
          punctuation_style = "japanese";
          shift_one_word = true;
          show_typed_input = false;
          simeji_cloud = false;
          stepwise_transliteration = false;
          suggestions = true;
          theme = "adwaita";
          typed_input_style = "romaji";
          undo_commit = true;
          update_check = false;
          window_fade = true;
        };
        settings_app = {sidebar = "full";};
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
