{inputs, self, ...}: {
  # Hyprland module for an alternative Wayland session.
  flake.nixosModules.hyprland = {
    pkgs,
    lib,
    config,
    ...
  }: let
    system = pkgs.stdenv.hostPlatform.system;
    selfpkgs = self.packages.${system};
    pkgsUnstable = inputs.nixpkgs-unstable.legacyPackages.${system};
    user = config.preferences.user.name;
    theme = self.themeNoHash;

    dmsPkg =
      if inputs.dms.packages.${system} ? dank-material-shell
      then inputs.dms.packages.${system}.dank-material-shell
      else inputs.dms.packages.${system}.default;

    hasHyprscrollingPlugin = pkgsUnstable.hyprlandPlugins ? hyprscrolling;
    hyprscrolling = lib.optionalAttrs hasHyprscrollingPlugin pkgsUnstable.hyprlandPlugins.hyprscrolling;

    hyprlandConf = ''
      monitor = eDP-1,1920x1080@60,0x0,1

      exec-once = ${lib.getExe dmsPkg}
      exec-once = ${pkgs.swayidle}/bin/swayidle -w timeout 900 '${lib.getExe dmsPkg} ipc call lock lock'

      env = XDG_CURRENT_DESKTOP,Hyprland
      env = XDG_SESSION_TYPE,wayland
      env = QT_QPA_PLATFORM,wayland
      env = QT_WAYLAND_DISABLE_WINDOWDECORATION,1
      env = NIXOS_OZONE_WL,1
      env = MOZ_ENABLE_WAYLAND,1
      env = ELECTRON_OZONE_PLATFORM_HINT,auto
      env = TERMINAL,alacritty

      input {
        kb_layout = eu
        repeat_rate = 40
        repeat_delay = 250
        follow_mouse = 1
        touchpad {
          natural_scroll = true
          tap-to-click = true
        }
      }

      general {
        gaps_in = 5
        gaps_out = 8
        border_size = 2
        col.active_border = rgb(${theme.base0B})
        col.inactive_border = rgb(${theme.base01})
        layout = scrolling
      }

      decoration {
        rounding = 0
        shadow {
          enabled = false
        }
        blur {
          enabled = false
        }
      }

      animations {
        enabled = false
      }

      ${lib.optionalString hasHyprscrollingPlugin ''
        plugin {
          hyprscrolling {
            fullscreen_on_one_column = true
            column_width = 0.5
            focus_fit_method = 1
          }
        }

        plugin = ${pkgsUnstable.hyprlandPlugins.hyprscrolling}/lib/libhyprscrolling.so
      ''}

      $mod = SUPER

      bind = $mod, Return, exec, ${lib.getExe selfpkgs.alacritty}
      bind = $mod, B, exec, firefox
      bind = $mod, E, exec, emacsclient -c -a ""
      bind = $mod, Shift E, exec, emacs
      bind = $mod, Q, killactive,
      bind = $mod, F, fullscreen, 1
      bind = $mod, Shift F, fullscreen, 0
      bind = $mod, Space, togglefloating,
      bind = $mod, S, exec, ${lib.getExe dmsPkg} ipc call spotlight toggle
      bind = $mod, N, exec, ${lib.getExe dmsPkg} ipc call notifications toggle
      bind = $mod, D, exec, ${lib.getExe dmsPkg} ipc call dash toggle ""
      bind = $mod, ALT L, exec, ${lib.getExe dmsPkg} ipc call lock lock
      bind = $mod, Shift Q, exec, ${lib.getExe dmsPkg} ipc call powermenu toggle

      # Scrolling layout (Niri-like vertical/column movement)
      bind = $mod, H, layoutmsg, focus l
      bind = $mod, L, layoutmsg, focus r
      bind = $mod, K, layoutmsg, focus u
      bind = $mod, J, layoutmsg, focus d
      bind = $mod SHIFT, H, layoutmsg, move -col
      bind = $mod SHIFT, L, layoutmsg, move +col
      bind = $mod SHIFT, K, layoutmsg, move u
      bind = $mod SHIFT, J, layoutmsg, move d
      bind = $mod, 1, workspace, 1
      bind = $mod, 2, workspace, 2
      bind = $mod, 3, workspace, 3
      bind = $mod, 4, workspace, 4
      bind = $mod, 5, workspace, 5
      bind = $mod, 6, workspace, 6
      bind = $mod, 7, workspace, 7
      bind = $mod, 8, workspace, 8
      bind = $mod, 9, workspace, 9
      bind = $mod SHIFT, 1, movetoworkspace, 1
      bind = $mod SHIFT, 2, movetoworkspace, 2
      bind = $mod SHIFT, 3, movetoworkspace, 3
      bind = $mod SHIFT, 4, movetoworkspace, 4
      bind = $mod SHIFT, 5, movetoworkspace, 5
      bind = $mod SHIFT, 6, movetoworkspace, 6
      bind = $mod SHIFT, 7, movetoworkspace, 7
      bind = $mod SHIFT, 8, movetoworkspace, 8
      bind = $mod SHIFT, 9, movetoworkspace, 9

      # Existing tools
      bind = , Print, exec, screenshot region
      bind = CTRL, Print, exec, screenshot screen
      bind = ALT, Print, exec, screenshot copy-region
      bind = $mod, Print, exec, screenshot menu
      bindle = , XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+
      bindle = , XF86AudioLowerVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-
      bindl = , XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
      bindl = , XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
      bindle = , XF86MonBrightnessUp, exec, ${lib.getExe pkgs.brightnessctl} -q set 5%+
      bindle = , XF86MonBrightnessDown, exec, ${lib.getExe pkgs.brightnessctl} -q set 5%-
      bindl = , XF86AudioPlay, exec, ${lib.getExe pkgs.playerctl} play-pause
      bindl = , XF86AudioNext, exec, ${lib.getExe pkgs.playerctl} next
      bindl = , XF86AudioPrev, exec, ${lib.getExe pkgs.playerctl} previous
    '';
  in {
    imports = [
      inputs.dms.nixosModules.dank-material-shell
    ];

    programs.hyprland = {
      enable = true;
      package = pkgsUnstable.hyprland;
      portalPackage = pkgsUnstable.xdg-desktop-portal-hyprland;
      # Preserve the existing default session configuration.
      withUWSM = false;
    };

    # DMS shell for the Hyprland session. Disable modules not required for parity.
    programs.dank-material-shell = {
      enable = true;
      package = dmsPkg;
      systemd.target = "hyprland-session.target";
      enableDynamicTheming = false;
    };

    # Extra session only; do not touch services.greetd.settings.default_session.
    services.displayManager.sessionPackages = [pkgsUnstable.hyprland];

    environment.systemPackages = [
      selfpkgs.alacritty
      dmsPkg
      pkgs.wl-clipboard
      pkgs.grim
      pkgs.slurp
      pkgs.satty
      pkgs.brightnessctl
      pkgs.playerctl
      pkgs.swayidle
      pkgs.libnotify
    ] ++ lib.optionals hasHyprscrollingPlugin [pkgsUnstable.hyprlandPlugins.hyprscrolling];

    hjem.users.${user} = {
      xdg.config.files."hypr/hyprland.conf".text = hyprlandConf;

      # DMS settings: keep modules equivalent to Noctalia, disable extras.
      xdg.config.files."DankMaterialShell/settings.json".text = builtins.toJSON {
        theme = "Gruvbox";
        darkMode = true;
        dynamicTheming = false;
        modules = {
          bar = true;
          launcher = true;
          notifications = true;
          controlCenter = true;
          clock = true;
          calendar = true;
          workspaces = true;
          activeWindow = true;
          media = true;
          volume = true;
          network = true;
          battery = true;
          tray = true;
          sysmon = true;
          sessionMenu = true;
          lockScreen = true;
          wallpaper = true;
          settings = true;
          # Disable non-essential modules for this configuration.
          weather = false;
          telemetry = false;
          plugins = false;
        };
      };
    };
  };
}
