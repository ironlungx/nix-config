{
  lib,
  pkgs,
  inputs,
  config,
  ...
}:
{
  imports = [
    inputs.niri.homeModules.niri
    inputs.niri.homeModules.stylix
  ];

  config.home.packages = with pkgs; [
    playerctl
    cliphist
    wl-clipboard
    grim
    slurp
    swayosd
    flameshot
    libnotify
    pamixer
    hyprpaper
    xwayland-satellite
    swaybg
    wayscriber
  ];

  config.programs.niri = {
    package = pkgs.niri;
    enable = true;
    settings = {
      input = {
        warp-mouse-to-focus = {
          enable = true;
          mode = "center-xy";
        };

        keyboard = {
          xkb = {
            layout = config.myhm.keyboardLayout;
            options = "grp:win_space_toggle,ctrl:nocaps";
          };
          repeat-delay = if config.myhm.isLaptop then 262 else 200;
          repeat-rate = if config.myhm.isLaptop then 23 else 40;
        };

        touchpad = {
          enable = true;
          scroll-factor = 0.6;
        };

        mouse = {
          accel-profile = "flat";
          natural-scroll = false;
        };
      };

      gestures = {
        hot-corners.enable = false;
      };

      overview = {
        backdrop-color = config.lib.stylix.colors.withHashtag.base00;
      };

      window-rules = [
        {
          geometry-corner-radius =
            let
              radius = 10.0;
            in
            {
              bottom-left = radius;
              bottom-right = radius;
              top-left = radius;
              top-right = radius;
            };
          clip-to-geometry = true;
          draw-border-with-background = false;
        }
      ];

      environment = {
        DISPLAY = ":0";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
      };

      prefer-no-csd = true;

      spawn-at-startup = [
        {
          command = [
            "dbus-update-activation-environment"
            "--systemd"
            "DISPLAY"
            "WAYLAND_DISPLAY"
          ];
        }
        {
          command = [
            "swaybg"
            "-i"
            "${config.stylix.image}"
          ];
        }
        {
          command = [ "${pkgs.dunst}/bin/dunst" ];
        }
        (lib.mkIf (config.myhm.isLaptop == false) {
          command = [
            "${pkgs.wayscriber}/bin/wayscriber"
            "--daemon"
          ];
        })
        {
          command = [ "swayosd-server" ];
        }
        (lib.mkIf config.myhm.wlsunset.enable {
          command = [ "wlsunset" ];
        })
        {
          command = [ "waybar" ];
        }
        {
          command = [
            "${pkgs.wl-clipboard}/bin/wl-paste "
            "--type"
            "text "
            "--watch"
            "cliphist"
            "store"
          ];
        }
        {
          command = [
            "${pkgs.wl-clipboard}/bin/wl-paste "
            "--type "
            "image"
            "--watch"
            "cliphist"
            "store"
          ];
        }

        {
          command = [ "blueman-applet" ];
        }

        {
          command = [
            "${pkgs.xwayland-satellite}/bin/xwayland-satellite"
          ];
        }
        (lib.mkIf (config.myhm.terminal == "foot") {
          command = [
            "foot --server"
          ];
        })
      ];

      layout = {
        border = {
          enable = true;
          width = 2;
        };

        preset-column-widths = [
          { proportion = 0.33333; }
          { proportion = 0.5; }
          { proportion = 0.66667; }
        ];

        default-column-width.proportion = 0.5;

        gaps = 10;

        center-focused-column = "never";
      };

      binds = {
        "Mod+1".action.focus-workspace = 1;
        "Mod+2".action.focus-workspace = 2;
        "Mod+3".action.focus-workspace = 3;
        "Mod+4".action.focus-workspace = 4;
        "Mod+5".action.focus-workspace = 5;
        "Mod+6".action.focus-workspace = 6;
        "Mod+7".action.focus-workspace = 7;
        "Mod+8".action.focus-workspace = 8;
        "Mod+9".action.focus-workspace = 9;
        "Mod+0".action.focus-workspace = 10;

        "Mod+Tab".action.focus-monitor-next = { };
        "Mod+Shift+Tab".action.move-column-to-monitor-next = { };

        "Mod+Shift+0".action.move-column-to-workspace = 10;
        "Mod+Shift+1".action.move-column-to-workspace = 1;
        "Mod+Shift+2".action.move-column-to-workspace = 2;
        "Mod+Shift+3".action.move-column-to-workspace = 3;
        "Mod+Shift+4".action.move-column-to-workspace = 4;
        "Mod+Shift+5".action.move-column-to-workspace = 5;
        "Mod+Shift+6".action.move-column-to-workspace = 6;
        "Mod+Shift+7".action.move-column-to-workspace = 7;
        "Mod+Shift+8".action.move-column-to-workspace = 8;
        "Mod+Shift+9".action.move-column-to-workspace = 9;

        "Mod+Return".action.spawn = [ config.myhm.terminal ];
        "Mod+Control+Return".action.spawn = [
          "${config.myhm.browser}"
        ];

        "Mod+B".action.spawn-sh =
          "bluetooth-menu --font ${pkgs.nerd-fonts.iosevka}/share/fonts/truetype/NerdFonts/IosevkaTerm/IosevkaTermNerdFontMono-Regular.ttf";

        "Mod+P".action.spawn-sh =
          if config.myhm.launcher == "tofi" then
            "tofi-drun --font ${pkgs.nerd-fonts.iosevka}/share/fonts/truetype/NerdFonts/IosevkaTerm/IosevkaTermNerdFontMono-Regular.ttf | bash"
          else
            "rofi -show drun";
        "Mod+Shift+P".action.spawn-sh =
          if config.myhm.launcher == "tofi" then
            "tofi-run --font ${pkgs.nerd-fonts.iosevka}/share/fonts/truetype/NerdFonts/IosevkaTerm/IosevkaTermNerdFontMono-Regular.ttf | bash"
          else
            "rofi -show drun";
        "Mod+Control+Escape".action.spawn-sh = [ "pkill niri" ];
        "Mod+Escape".action.spawn-sh = [ "hyprlock --grace 4" ];

        "Mod+Shift+Q".action.close-window = { };

        "Mod+R".action.switch-preset-column-width = { };
        "Mod+F".action.maximize-column = { };
        "Mod+C".action.center-column = { };

        "Mod+H".action.focus-column-left = { };
        "Mod+J".action.focus-window-or-workspace-down = { };
        "Mod+K".action.focus-window-or-workspace-up = { };
        "Mod+L".action.focus-column-right = { };

        "Mod+S".action.spawn-sh = [ "pkill -SIGUSR1 wayscriber" ];

        "Mod+O".action.toggle-overview = { };
        "Mod+V".action.spawn-sh = [
          "cliphist list | rofi -dmenu -display-columns 2 | cliphist decode | wl-copy"
        ];

        "Mod+Control+H".action.move-column-left = { };
        "Mod+Control+J".action.move-window-to-monitor-down = { };
        "Mod+Control+K".action.move-window-to-monitor-up = { };
        "Mod+Control+L".action.move-column-right = { };

        "Mod+Shift+H".action.set-column-width = "-10%";
        "Mod+Shift+L".action.set-column-width = "+10%";
        "Mod+Shift+K".action.set-window-height = "+10%";
        "Mod+Shift+J".action.set-window-height = "-10%";

        "Mod+Comma".action.consume-or-expel-window-left = { };
        "Mod+Period".action.consume-or-expel-window-right = { };

        "Mod+T".action.toggle-window-floating = { };
        "Mod+Shift+T".action.switch-focus-between-floating-and-tiling = { };

        "Mod+M".action.screenshot = { };
        "Mod+Z" = {
          allow-when-locked = true;
          action.spawn-sh = [ "playerctl play-pause" ];
        };

        "XF86AudioRaiseVolume" = {
          allow-when-locked = true;
          action.spawn-sh = [ "${pkgs.swayosd}/bin/swayosd-client --output-volume=+5" ];
        };

        "XF86AudioLowerVolume" = {
          allow-when-locked = true;
          action.spawn-sh = [
            "${pkgs.swayosd}/bin/swayosd-client --output-volume=-5"
          ];
        };

        "XF86AudioMute" = {
          allow-when-locked = true;
          action.spawn-sh = [
            "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
          ];
        };

        "XF86MonBrightnessDown" = {
          allow-when-locked = true;
          action.spawn-sh = [
            "${pkgs.swayosd}/bin/swayosd-client --brightness lower"
          ];
        };
        "XF86MonBrightnessUp" = {
          allow-when-locked = true;
          action.spawn-sh = [
            "${pkgs.swayosd}/bin/swayosd-client --brightness raise"
          ];
        };

        "XF86AudioNext" = {
          allow-when-locked = true;
          action.spawn-sh = [ "playerctl next" ];
        };
        "XF86AudioPrev" = {
          allow-when-locked = true;
          action.spawn-sh = [ "playerctl previous" ];
        };

        "XF86AudioPause" = {
          allow-when-locked = true;
          action.spawn-sh = [ "playerctl play-pause" ];
        };
        "XF86AudioPlay" = {
          allow-when-locked = true;
          action.spawn-sh = [ "playerctl play-pause" ];
        };

      };

      animations = {
        enable = true;
      };
    };
  };
}
