{
  inputs,
  self,
  lib,
  ...
}: {
  flake.wrappersModules.niri = {
    config,
    lib,
    pkgs,
    ...
  }: {
    options.terminal = lib.mkOption {
      type = lib.types.str;
      default = "alacritty";
    };

    config = {
      settings = let
        noctaliaExe = lib.getExe self.packages.${config.pkgs.stdenv.hostPlatform.system}.noctalia-shell;

        menuItems = [
          {
            key = "b";
            desc = "Bluetooth";
            cmd = "${noctaliaExe} ipc call bluetooth togglePanel";
          }
          {
            key = "w";
            desc = "Wifi";
            cmd = "${noctaliaExe} ipc call wifi togglePanel";
          }
          {
            key = "f";
            desc = "Firefox";
            cmd = "firefox";
          }
          {
            key = "c";
            desc = "Chromium";
            cmd = "chromium";
          }
          {
            key = "e";
            desc = "Emacs";
            cmd = "emacs";
          }
          {
            key = "t";
            desc = "Telegram";
            cmd = "telegram-desktop";
          }
          {
            key = "r";
            desc = "RustDesk";
            cmd = "rustdesk";
          }
          {
            key = "m";
            desc = "mpv";
            cmd = "mpv";
          }
          {
            key = "s";
            desc = "Pavucontrol";
            cmd = "${lib.getExe pkgs.pavucontrol}";
          }
        ];
      in {
        prefer-no-csd = _: {};

        input = {
          focus-follows-mouse = _: {};

          keyboard = {
            xkb.layout = "eu";
            repeat-rate = 40;
            repeat-delay = 250;
          };

          touchpad = {
            natural-scroll = _: {};
            tap = _: {};
          };

          mouse.accel-profile = "flat";
        };

        binds = {
          "Mod+Return".spawn = config.terminal;
          "Mod+E".spawn = "emacs";

          "Mod+B".spawn = "firefox";
          "Mod+Shift+B".spawn = "chromium";

          "Mod+Q".close-window = _: {};
          "Mod+F".maximize-column = _: {};
          "Mod+G".fullscreen-window = _: {};
          "Mod+Shift+F".toggle-window-floating = _: {};
          "Mod+C".center-column = _: {};

          "Mod+H".focus-column-left = _: {};
          "Mod+L".focus-column-right = _: {};
          "Mod+K".focus-window-up = _: {};
          "Mod+J".focus-window-down = _: {};

          "Mod+Left".focus-column-left = _: {};
          "Mod+Right".focus-column-right = _: {};
          "Mod+Up".focus-window-up = _: {};
          "Mod+Down".focus-window-down = _: {};

          "Mod+Shift+H".move-column-left = _: {};
          "Mod+Shift+L".move-column-right = _: {};
          "Mod+Shift+K".move-window-up = _: {};
          "Mod+Shift+J".move-window-down = _: {};

          "Mod+1".focus-workspace = "w0";
          "Mod+2".focus-workspace = "w1";
          "Mod+3".focus-workspace = "w2";
          "Mod+4".focus-workspace = "w3";
          "Mod+5".focus-workspace = "w4";
          "Mod+6".focus-workspace = "w5";
          "Mod+7".focus-workspace = "w6";
          "Mod+8".focus-workspace = "w7";
          "Mod+9".focus-workspace = "w8";
          "Mod+0".focus-workspace = "w9";

          "Mod+Shift+1".move-column-to-workspace = "w0";
          "Mod+Shift+2".move-column-to-workspace = "w1";
          "Mod+Shift+3".move-column-to-workspace = "w2";
          "Mod+Shift+4".move-column-to-workspace = "w3";
          "Mod+Shift+5".move-column-to-workspace = "w4";
          "Mod+Shift+6".move-column-to-workspace = "w5";
          "Mod+Shift+7".move-column-to-workspace = "w6";
          "Mod+Shift+8".move-column-to-workspace = "w7";
          "Mod+Shift+9".move-column-to-workspace = "w8";
          "Mod+Shift+0".move-column-to-workspace = "w9";

          "Mod+S".spawn-sh = "${noctaliaExe} ipc call launcher toggle";
          "Mod+V".spawn-sh = "${config.pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          "Mod+Shift+C".spawn-sh = "emacsclient -e '(org-capture)'";
          "Mod+Alt+E".spawn-sh = "emacsclient --eval '(emacs-everywhere)'";

          "XF86AudioRaiseVolume".spawn-sh = "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+";
          "XF86AudioLowerVolume".spawn-sh = "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-";
          "XF86AudioMute".spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          "XF86AudioMicMute".spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";

          "XF86MonBrightnessUp".spawn-sh = "${lib.getExe config.pkgs.brightnessctl} -q set 5%+";
          "XF86MonBrightnessDown".spawn-sh = "${lib.getExe config.pkgs.brightnessctl} -q set 5%-";

          "XF86AudioPlay".spawn-sh = "${lib.getExe config.pkgs.playerctl} play-pause";
          "XF86AudioNext".spawn-sh = "${lib.getExe config.pkgs.playerctl} next";
          "XF86AudioPrev".spawn-sh = "${lib.getExe config.pkgs.playerctl} previous";

          "Mod+Ctrl+H".set-column-width = "-5%";
          "Mod+Ctrl+L".set-column-width = "+5%";
          "Mod+Ctrl+J".set-window-height = "-5%";
          "Mod+Ctrl+K".set-window-height = "+5%";

          "Mod+WheelScrollDown".focus-column-left = _: {};
          "Mod+WheelScrollUp".focus-column-right = _: {};
          "Mod+Ctrl+WheelScrollDown".focus-workspace-down = _: {};
          "Mod+Ctrl+WheelScrollUp".focus-workspace-up = _: {};

          "Mod+Ctrl+S".spawn-sh = "${lib.getExe config.pkgs.grim} -l 0 - | ${config.pkgs.wl-clipboard}/bin/wl-copy";

          "Mod+Shift+E".spawn-sh = "${config.pkgs.wl-clipboard}/bin/wl-paste | ${lib.getExe config.pkgs.swappy} -f -";

          "Mod+Shift+S".spawn-sh = lib.getExe (config.pkgs.writeShellApplication {
            name = "screenshot";
            text = ''
              ${lib.getExe config.pkgs.grim} -g "$(${lib.getExe config.pkgs.slurp} -w 0)" - \
              | ${config.pkgs.wl-clipboard}/bin/wl-copy
            '';
          });

          "Mod+D".spawn-sh = self.mkWhichKeyExe config.pkgs menuItems;

          # Help shortcut: shows the same command menu.
          "Mod+Shift+Slash".spawn-sh = self.mkWhichKeyExe config.pkgs menuItems;
        };

        layout = {
          gaps = 5;

          focus-ring = {
            width = 2;
            active-color = "#${self.themeNoHash.base09}";
          };
        };

        workspaces = let
          settings = {layout.gaps = 5;};
        in {
          "w0" = settings;
          "w1" = settings;
          "w2" = settings;
          "w3" = settings;
          "w4" = settings;
          "w5" = settings;
          "w6" = settings;
          "w7" = settings;
          "w8" = settings;
          "w9" = settings;
        };

        xwayland-satellite.path = lib.getExe config.pkgs.xwayland-satellite;

        spawn-at-startup = [
          noctaliaExe
          "${lib.getExe pkgs.wl-clip-persist} --clipboard regular"
        ];
      };
    };
  };

  perSystem = {
    pkgs,
    self',
    ...
  }: {
    packages.niri = inputs.wrapper-modules.wrappers.niri.wrap {
      inherit pkgs;
      imports = [self.wrappersModules.niri];
      terminal = lib.getExe self'.packages.alacritty;
      "config.kdl" = {
        content = builtins.readFile ./niri/config.kdl;
      };
      env = {
        EDITOR = lib.getExe self'.packages.emacs;
      };
    };
  };
}
