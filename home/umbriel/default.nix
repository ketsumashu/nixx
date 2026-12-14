{
  inputs,
  config,
  pkgs,
  ...
}:
{
  imports = [ inputs.umbriel.homeModules.default ];

  home.packages = [ pkgs.brightnessctl ];
  systemd.user.packages = [ config.programs.umbriel.package ];

  programs.umbriel = {
    enable = true;
    settings = {
      general = {
        show_cheatsheet = false;
        focus_on_activate = true;
        autostart = [
          "steam -silent"
          "zmkbatx"
          "yaskkserv2 --google-suggest ${config.home.homeDirectory}/nixx/home/libskk/jisyo.yaskkserv2 && fcitx5"
          "sleep 5 && discord --gtk-version=4 --ozone-platform-hint=auto --wayland-text-input-version=3"
          "sleep 10 && openrgb --startminimized -p ${config.home.homeDirectory}/.config/OpenRGB/pro.orp"
        ];
      };

      environment = {
        BROWSER = "zen-beta";
        QT_QPA_PLATFORM = "wayland";
        QT_QPA_PLATFORMTHEME = "qt6ct";
        QT_AUTO_SCREEN_SCALE_FACTOR = "1";
        QT_IM_MODULE = "fcitx";
        GTK_IM_MODULE = "fcitx";
        XMODIFIERS = "@im=fcitx";
      };

      input = {
        keyboard = {
          layout = "us";
          options = "ctrl:nocaps";
          repeat_delay = 270;
          repeat_rate = 50;
        };
        touchpad = {
          tap = true;
          natural_scroll = true;
        };
        mouse = {
          sensitivity = 0.4;
          accel_profile = "flat";
          # Umbriel has no mouse equivalent of niri's scroll-factor.
        };
        cursor.follows_focus = true;
      };

      layout = {
        mode = "scrolling";
        gap = 8;
        extent_presets = [
          0.33333
          0.5
          0.66667
        ];
        scrolling = {
          default_extent_fraction = 0.5;
          center_focused = "never";
          center_underfull_strip = false;
        };
        struts = {
          top = 0;
          left = 0;
          right = 0;
          bottom = 0;
        };
      };

      appearance = {
        prefer_no_csd = true;
        border_width = 1;
        outer_border_width = 0;
        corner_radius = 16;
        blur = {
          enabled = true;
          saturation = 1.5;
          noise = 0.08;
          passes = 3;
          radius = 3;
        };
        shadow = {
          enabled = true;
          softness = 30;
          offset_x = 0;
          offset_y = 5;
        };
      };

      output = {
        DP-2 = {
          mode = "2560x1440@100.000";
          scale = 1.0;
          transform = "normal";
          position = [
            0
            0
          ];
        };
        DP-1 = {
          mode = "2560x1440@120.000";
          scale = 1.0;
          transform = "normal";
          position = [
            6400
            (-335)
          ];
        };
        HDMI-A-1 = {
          mode = "3840x2160@120.000";
          scale = 1.0;
          transform = "normal";
          position = [
            2560
            (-335)
          ];
        };
        iphone-duo = {
          mode = "2670x1878@120";
          scale = 1.5;
          # Center the inner display below HDMI-A-1.
          position = [
            3590
            1825
          ];
        };
      };

      window_rule = [
        {
          match.app_id = "^chromium-browser$";
          default_floating = true;
        }
        {
          match.title = "^bmz-player";
          default_fullscreen = true;
        }
        {
          match.app_id = "mcpelauncher-ui-qt$";
          default_floating = true;
        }
        {
          match.title = "Extension: (Bitwarden Password Manager) - Bitwarden — Zen Browser";
          default_floating = true;
        }
        {
          match.app_id = "^dev.noctalia.Noctalia.Settings$";
          default_floating = true;
        }
        {
          match.app_id = "^gamescope";
          default_fullscreen = true;
        }
        {
          match.app_id = "^kitty$|^com\\.mitchellh\\.ghostty$|wezterm$|foot$|zen-beta$|noctalia$|^dev\\.noctalia\\.Noctalia$";
          blur = true;
          blur_client_requests = false;
          blur_optimized = false;
        }
        # niri's max-width/max-height constraints have no Umbriel equivalent.
        {
          match.app_id = "pwvucontrol$|xdg-desktop-portal-gtk$";
          default_floating = true;
        }
        {
          match.title = "^Select File|^Open Files|^Bitwarden";
          default_floating = true;
        }
        {
          match.app_id = "discord$";
          default_output = "DP-2";
          default_scrolling_extent = 1.0;
          default_focused = false;
        }
        {
          match.app_id = "^steam$";
          default_floating = true;
        }
        {
          match.title = "^Steam$";
          default_output = "HDMI-A-1";
          default_scrolling_extent = 1.0;
          default_floating = false;
        }
        {
          match = {
            app_id = "^steam$";
            title = "^notificationtoasts_\\d+_desktop$";
          };
          default_position = {
            x = 10;
            y = 10;
            anchor = "bottom_right";
          };
          default_focused = false;
        }
      ];

      layer_rule = [
        {
          match.namespace = ''^noctalia-(bar-[^"]+|notification|dock|panel|attached-panel|osd|launcher)$'';
          blur = true;
          blur_ignore_alpha = 0.4;
          blur_optimized = false;
          blur_popups = true;
        }
      ];

      include.optional.files = [ "noctalia.toml" ];

      # Chords follow ../niri/config.kdl; action names follow Umbriel's API.
      keybinds = {
        "Mod+Shift+Slash" = "cheatsheet-toggle";
        "Mod+Return" = "spawn ghostty";
        "Mod+B" = "spawn zen-beta";
        "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
        "Super+Alt+P" = "spawn noctalia msg panel-toggle session";

        "XF86AudioRaiseVolume" = {
          action = "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+";
          allow_when_locked = true;
        };
        "XF86AudioLowerVolume" = {
          action = "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-";
          allow_when_locked = true;
        };
        "XF86AudioMute" = {
          action = "spawn wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          allow_when_locked = true;
        };
        "XF86AudioMicMute" = {
          action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          allow_when_locked = true;
        };
        "XF86MonBrightnessUp" = {
          action = "spawn brightnessctl --class=backlight set +10%";
          allow_when_locked = true;
        };
        "XF86MonBrightnessDown" = {
          action = "spawn brightnessctl --class=backlight set 10%-";
          allow_when_locked = true;
        };

        "Mod+O" = {
          action = "overview-toggle";
          repeat = false;
        };
        "Mod+X" = {
          action = "window-close";
          repeat = false;
        };
        "Mod+Left" = "window-focus-left";
        "Mod+Down" = "window-focus-down";
        "Mod+Up" = "window-focus-up";
        "Mod+Right" = "window-focus-right";
        "Mod+H" = "window-focus-left";
        "Mod+J" = "window-focus-down";
        "Mod+K" = "window-focus-up";
        "Mod+L" = "window-focus-right";

        "Mod+Ctrl+Left" = "column-move-left";
        "Mod+Ctrl+Down" = "window-move-down";
        "Mod+Ctrl+Up" = "window-move-up";
        "Mod+Ctrl+Right" = "column-move-right";
        "Mod+Ctrl+H" = "column-move-left";
        "Mod+Ctrl+J" = "window-move-down";
        "Mod+Ctrl+K" = "window-move-up";
        "Mod+Ctrl+L" = "column-move-right";

        "Mod+Home" = "column-focus-first";
        "Mod+End" = "column-focus-last";
        "Mod+Ctrl+Home" = "column-move-to-first";
        "Mod+Ctrl+End" = "column-move-to-last";

        "Mod+Shift+Left" = "output-focus-left";
        "Mod+Shift+Down" = "output-focus-down";
        "Mod+Shift+Up" = "output-focus-up";
        "Mod+Shift+Right" = "output-focus-right";
        "Mod+Shift+H" = "output-focus-left";
        "Mod+Shift+J" = "output-focus-down";
        "Mod+Shift+K" = "output-focus-up";
        "Mod+Shift+L" = "output-focus-right";

        "Mod+Shift+Ctrl+Left" = "column-move-to-output-left";
        "Mod+Shift+Ctrl+Down" = "column-move-to-output-down";
        "Mod+Shift+Ctrl+Up" = "column-move-to-output-up";
        "Mod+Shift+Ctrl+Right" = "column-move-to-output-right";
        "Mod+Shift+Ctrl+H" = "column-move-to-output-left";
        "Mod+Shift+Ctrl+J" = "column-move-to-output-down";
        "Mod+Shift+Ctrl+K" = "column-move-to-output-up";
        "Mod+Shift+Ctrl+L" = "column-move-to-output-right";

        "Mod+Page_Down" = "workspace-next";
        "Mod+Page_Up" = "workspace-previous";
        "Mod+U" = "workspace-previous";
        "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next";
        "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous";
        "Mod+Ctrl+U" = "column-move-to-workspace-next";
        "Mod+Ctrl+I" = "column-move-to-workspace-previous";

        "Mod+Shift+Page_Down" = "workspace-move-down";
        "Mod+Shift+Page_Up" = "workspace-move-up";
        "Mod+Shift+U" = "workspace-move-down";
        "Mod+Shift+I" = "workspace-move-up";
        "Mod+WheelDown" = {
          action = "window-focus-right";
          cooldown_ms = 150;
        };
        "Mod+WheelUp" = {
          action = "window-focus-left";
          cooldown_ms = 150;
        };
        "Mod+Ctrl+WheelDown" = {
          action = "workspace-next";
          cooldown_ms = 150;
        };
        "Mod+Ctrl+WheelUp" = {
          action = "workspace-previous";
          cooldown_ms = 150;
        };
        "Mod+Shift+WheelDown" = "output-focus-right";
        "Mod+Shift+WheelUp" = "output-focus-left";
        "Mod+Ctrl+Shift+WheelDown" = "column-move-right";
        "Mod+Ctrl+Shift+WheelUp" = "column-move-left";

        "Mod+1" = "workspace-switch --index 1";
        "Mod+2" = "workspace-switch --index 2";
        "Mod+3" = "workspace-switch --index 3";
        "Mod+4" = "workspace-switch --index 4";
        "Mod+5" = "workspace-switch --index 5";
        "Mod+6" = "workspace-switch --index 6";
        "Mod+7" = "workspace-switch --index 7";
        "Mod+8" = "workspace-switch --index 8";
        "Mod+9" = "workspace-switch --index 9";
        "Mod+Ctrl+1" = "column-move-to-workspace --index 1";
        "Mod+Ctrl+2" = "column-move-to-workspace --index 2";
        "Mod+Ctrl+3" = "column-move-to-workspace --index 3";
        "Mod+Ctrl+4" = "column-move-to-workspace --index 4";
        "Mod+Ctrl+5" = "column-move-to-workspace --index 5";
        "Mod+Ctrl+6" = "column-move-to-workspace --index 6";
        "Mod+Ctrl+7" = "column-move-to-workspace --index 7";
        "Mod+Ctrl+8" = "column-move-to-workspace --index 8";
        "Mod+Ctrl+9" = "column-move-to-workspace --index 9";

        "Mod+BracketLeft" = "window-consume-or-expel-left";
        "Mod+BracketRight" = "window-consume-or-expel-right";
        # No equivalent actions in the pinned Umbriel revision:
        # Mod+Comma: consume-window-into-column
        # Mod+Period: expel-window-from-column
        # Mod+Ctrl+R: reset-window-height
        # Mod+Ctrl+F: expand-column-to-available-width
        # Mod+Ctrl+C: center-visible-columns
        "Mod+R" = "window-cycle-primary-extent";
        "Mod+Shift+R" = "window-cycle-secondary-extent";
        "Mod+F" = "window-toggle-maximize";
        "Mod+Shift+F" = "window-toggle-fullscreen";
        "Mod+C" = "column-center";
        "Mod+Minus" = "window-modify-primary-extent -0.1";
        "Mod+Equal" = "window-modify-primary-extent 0.1";
        "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
        "Mod+Shift+Equal" = "window-modify-secondary-extent 0.1";
        "Mod+V" = "window-toggle-floating";
        "Mod+Shift+V" = "window-focus-switch-floating";
        "Mod+W" = "column-toggle-tabbed";

        "Mod+Escape" = {
          action = "shortcuts-inhibit-toggle";
          allow_when_inhibited = true;
        };
        "Mod+Shift+E" = "session-quit";
        "Ctrl+Alt+Delete" = "session-quit";
        "Mod+Alt+L" = "spawn noctalia msg session lock";
        "Mod+Alt+C" = "spawn noctalia msg panel-open clipboard";
      };
    };
  };
}
