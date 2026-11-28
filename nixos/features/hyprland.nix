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
      if inputs.dms.packages.${system} ? dms-shell
      then inputs.dms.packages.${system}.dms-shell
      else inputs.dms.packages.${system}.default;

    # DMS 2.1 requires Quickshell >= 0.3.2 for Hyprland 0.57 workspace support.
    quickshell = pkgsUnstable.quickshell;

    # Single desktop entry: the plain session, without the uwsm variant.
    hyprlandSession =
      (pkgs.runCommand "hyprland-session" {} ''
        mkdir -p $out/share/wayland-sessions
        cp ${pkgsUnstable.hyprland}/share/wayland-sessions/hyprland.desktop $out/share/wayland-sessions/
      '')
      // {
        providedSessions = ["hyprland"];
      };

    hyprlandLua = ''
      -- Hyprland configuration for the alternative Wayland session.

      hl.monitor({
        output = "eDP-1",
        mode = "preferred",
        position = "auto",
        scale = 1,
      })

      hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
      hl.env("XDG_SESSION_TYPE", "wayland")
      hl.env("QT_QPA_PLATFORM", "wayland")
      hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
      hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
      hl.env("NIXOS_OZONE_WL", "1")
      hl.env("MOZ_ENABLE_WAYLAND", "1")
      hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
      hl.env("TERMINAL", "${lib.getExe selfpkgs.alacritty}")
      hl.env("XCURSOR_THEME", "capitaine-cursors")
      hl.env("XCURSOR_SIZE", "24")
      -- greetd starts the session with a minimal PATH; give Hyprland and its
      -- children the system and user profiles so DMS, qs and the desktop
      -- utilities resolve correctly.
      hl.env("PATH", "/run/wrappers/bin:/run/current-system/sw/bin:/etc/profiles/per-user/${user}/bin:/home/${user}/.nix-profile/bin:/nix/var/nix/profiles/default/bin")

      hl.on("hyprland.start", function()
        hl.exec_cmd("${dmsPkg}/bin/dms run")
        hl.exec_cmd("${pkgs.swayidle}/bin/swayidle -w timeout 900 '${dmsPkg}/bin/dms ipc call lock lock'")
      end)

      hl.config({
        general = {
          gaps_in = 5,
          gaps_out = 8,
          border_size = 2,
          col = {
            active_border = "rgba(${theme.base0B}ff)",
            inactive_border = "rgba(${theme.base01}ff)",
          },
          layout = "scrolling",
        },
        decoration = {
          rounding = 0,
          shadow = { enabled = false },
          blur = { enabled = false },
        },
        animations = { enabled = false },
        input = {
          kb_layout = "eu",
          repeat_rate = 40,
          repeat_delay = 250,
          follow_mouse = 1,
          sensitivity = 0,
          accel_profile = "flat",
          touchpad = {
            natural_scroll = true,
            tap_to_click = true,
          },
        },
        scrolling = {
          direction = "right",
          fullscreen_on_one_column = true,
          column_width = 0.5,
          focus_fit_method = 1,
        },
      })

      local mod = "SUPER"
      local dms = "${dmsPkg}/bin/dms"

      hl.bind(mod .. " + Return", hl.dsp.exec_cmd("${lib.getExe selfpkgs.alacritty}"))
      hl.bind(mod .. " + B", hl.dsp.exec_cmd("firefox"))
      hl.bind(mod .. " + E", hl.dsp.exec_cmd("emacsclient -c -a emacs"))
      hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("emacs"))
      hl.bind(mod .. " + Q", hl.dsp.window.close())
      hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
      hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
      hl.bind(mod .. " + Space", hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mod .. " + slash", hl.dsp.exec_cmd(dms .. " ipc call keybinds toggle"))

      hl.bind(mod .. " + S", hl.dsp.exec_cmd(dms .. " ipc call spotlight toggle"))
      hl.bind(mod .. " + N", hl.dsp.exec_cmd(dms .. " ipc call notifications toggle"))
      hl.bind(mod .. " + D", hl.dsp.exec_cmd(dms .. " ipc call dash toggle \"\""))
      hl.bind(mod .. " + CTRL + Return", hl.dsp.exec_cmd(dms .. " ipc call spotlight toggle"))
      hl.bind(mod .. " + ALT + L", hl.dsp.exec_cmd(dms .. " ipc call lock lock"))
      hl.bind(mod .. " + SHIFT + Q", hl.dsp.exec_cmd(dms .. " ipc call powermenu toggle"))
      hl.bind(mod .. " + CTRL + S", hl.dsp.exec_cmd(dms .. " ipc call settings toggle"))
      hl.bind(mod .. " + CTRL + C", hl.dsp.exec_cmd(dms .. " ipc call control-center toggle"))

      -- Niri-like scrolling and vertical window movement.
      hl.bind(mod .. " + H", hl.dsp.layout("focus l"))
      hl.bind(mod .. " + L", hl.dsp.layout("focus r"))
      hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))
      hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
      hl.bind(mod .. " + SHIFT + H", hl.dsp.layout("swapcol l"))
      hl.bind(mod .. " + SHIFT + L", hl.dsp.layout("swapcol r"))
      hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
      hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
      hl.bind(mod .. " + comma", hl.dsp.layout("move -col"))
      hl.bind(mod .. " + period", hl.dsp.layout("move +col"))

      for i = 1, 9 do
        hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
        hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
      end

      -- Existing desktop tools.
      hl.bind("Print", hl.dsp.exec_cmd("screenshot region"))
      hl.bind("CTRL + Print", hl.dsp.exec_cmd("screenshot screen"))
      hl.bind("ALT + Print", hl.dsp.exec_cmd("screenshot copy-region"))
      hl.bind(mod .. " + Print", hl.dsp.exec_cmd("screenshot menu"))

      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(dms .. " ipc call audio increment 5"), { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(dms .. " ipc call audio decrement 5"), { locked = true, repeating = true })
      hl.bind("XF86AudioMute", hl.dsp.exec_cmd(dms .. " ipc call audio mute"), { locked = true })
      hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(dms .. " ipc call mic mute"), { locked = true })
      hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(dms .. " ipc call brightness increment 5"), { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(dms .. " ipc call brightness decrement 5"), { locked = true, repeating = true })
      hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(dms .. " ipc call mpris playPause"), { locked = true })
      hl.bind("XF86AudioNext", hl.dsp.exec_cmd(dms .. " ipc call mpris next"), { locked = true })
      hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(dms .. " ipc call mpris previous"), { locked = true })
    '';
  in {
    programs.hyprland = {
      enable = true;
      package = pkgsUnstable.hyprland;
      portalPackage = pkgsUnstable.xdg-desktop-portal-hyprland;
      # Preserve the existing default session configuration.
      withUWSM = false;
    };

    # One Hyprland entry only; Niri remains the default greetd command.
    services.displayManager.sessionPackages = lib.mkForce [
      selfpkgs.niri
      hyprlandSession
    ];

    environment.systemPackages = [
      selfpkgs.alacritty
      dmsPkg
      quickshell
      pkgsUnstable.hyprland-guiutils
      pkgs.wl-clipboard
      pkgs.grim
      pkgs.slurp
      pkgs.satty
      pkgs.swayidle
      pkgs.libnotify
    ];

    hjem.users.${user} = {
      xdg.config.files."hypr/hyprland.lua".text = hyprlandLua;

      # Gruvbox custom theme for DMS.
      xdg.config.files."DankMaterialShell/gruvbox.json".text = builtins.toJSON {
        dark = {
          name = "Gruvbox Dark";
          primary = "#b8bb26";
          primaryText = "#282828";
          primaryContainer = "#98971a";
          secondary = "#8ec07c";
          surface = "#282828";
          surfaceText = "#ebdbb2";
          surfaceVariant = "#504945";
          surfaceVariantText = "#a89984";
          surfaceTint = "#b8bb26";
          background = "#282828";
          backgroundText = "#ebdbb2";
          outline = "#a89984";
          surfaceContainerLowest = "#1d2021";
          surfaceContainerLow = "#282828";
          surfaceContainer = "#32302f";
          surfaceContainerHigh = "#3c3836";
          surfaceContainerHighest = "#504945";
        };
        light = {
          name = "Gruvbox Light";
          primary = "#98971a";
          primaryText = "#fbf1c7";
          primaryContainer = "#b8bb26";
          secondary = "#689d6a";
          surface = "#fbf1c7";
          surfaceText = "#3c3836";
          surfaceVariant = "#ebdbb2";
          surfaceVariantText = "#7c6f64";
          surfaceTint = "#98971a";
          background = "#fbf1c7";
          backgroundText = "#3c3836";
          outline = "#7c6f64";
          surfaceContainerLowest = "#f9f5d7";
          surfaceContainerLow = "#fbf1c7";
          surfaceContainer = "#f2e5bc";
          surfaceContainerHigh = "#ebdbb2";
          surfaceContainerHighest = "#d5c4a1";
        };
      };

      # DMS settings: keep modules equivalent to Noctalia, disable extras.
      xdg.config.files."DankMaterialShell/settings.json".text = builtins.toJSON {
        currentThemeName = "custom";
        customThemeFile = "/home/${user}/.config/DankMaterialShell/gruvbox.json";
        radiusStrength = 0;
        radiusMode = "scale";
        fixedRadius = 0;
        darkMode = true;
        dynamicTheming = false;
        barConfigs = [
          {
            id = "default";
            name = "Main Bar";
            enabled = true;
            position = 0;
            screenPreferences = [ "all" ];
            showOnLastDisplay = true;
            leftWidgets = [ "launcherButton" "workspaceSwitcher" "focusedWindow" ];
            centerWidgets = [ "music" "clock" ];
            rightWidgets = [ "systemTray" "clipboard" "cpuUsage" "cpuTemp" { id = "memUsage"; showInGb = true; } "notificationButton" "battery" "controlCenterButton" ];
            spacing = 4;
            innerPadding = 2;
            barInsetPadding = -1;
            barLengthPadding = 0;
            barLengthMode = "full";
            barLengthPercent = 80;
            bottomGap = 0;
            attachToScreenEdge = false;
            followInterfaceStyle = true;
            transparency = 1.0;
            surfaceColor = "default";
            surfaceCustomColor = "#6750A4";
            widgetFollowInterfaceStyle = true;
            widgetTransparency = 1.0;
            squareCorners = false;
            noBackground = false;
            widgetStyle = "pills";
            maximizeWidgetIcons = false;
            maximizeWidgetText = false;
            widgetPadding = 8;
            batteryColorMode = "theme";
            gothCornersEnabled = false;
            gothCornerRadiusOverride = false;
            gothCornerRadiusValue = 12;
            borderEnabled = false;
            borderColor = "surfaceText";
            borderOpacity = 1.0;
            borderThickness = 1;
            widgetOutlineEnabled = false;
            widgetOutlineColor = "primary";
            widgetOutlineOpacity = 1.0;
            widgetOutlineThickness = 1;
            fontScale = 1.0;
            iconScale = 1.0;
            autoHide = false;
            autoHideStrict = false;
            autoHideDelay = 250;
            showOnWindowsOpen = false;
            openOnOverview = false;
            visible = true;
            popupGapsAuto = true;
            popupGapsManual = 4;
            maximizeDetection = true;
            useOverlayLayer = false;
            hideOnFullscreen = false;
            scrollEnabled = true;
            scrollXBehavior = "focusWindow";
            scrollYBehavior = "workspace";
            middleClickAction = "none";
            rightClickAction = "none";
            clickActionFollowMouse = false;
            shadowIntensity = 0;
            shadowOpacity = 60;
            shadowColorMode = "default";
            shadowCustomColor = "#000000";
            shadowDirectionMode = "inherit";
            shadowDirection = "top";
            clickThrough = false;
            hoverPopouts = false;
            hoverPopoutDelay = 150;
          }
        ];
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
          weather = false;
          telemetry = false;
          plugins = false;
        };
        # Wallpaper cycling (equivalent to Noctalia's 30-minute random rotation).
        wallpaperCyclingEnabled = true;
        wallpaperCyclingRandom = true;
        wallpaperCyclingRecursive = true;
        wallpaperCyclingMode = "interval";
        wallpaperCyclingInterval = 1800;
        wallpaperCyclingFolderPath = "/home/${user}/Pictures/Wallpapers";
        wallpaperPathDark = "${self.wallpaper}";
        wallpaperPathLight = "${self.wallpaper}";

        weatherEnabled = false;
        lockScreenShowWeather = false;
      };
    };
  };
}
