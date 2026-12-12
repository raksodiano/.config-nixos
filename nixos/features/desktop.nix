{self, ...}: {
  flake.nixosModules.desktop = {
    pkgs,
    config,
    ...
  }: let
    selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
  in {
    imports = [
      self.nixosModules.gtk
      self.nixosModules.pipewire
      self.nixosModules.browser
      self.nixosModules.tmux
    ];

    # Link Hyprland config to mutable repo files so fixes apply immediately.
    hjem.users.${config.preferences.user.name}.files = {
      ".config/hypr/hyprland.conf".source = "/home/${config.preferences.user.name}/.config-nixos/wrappedPrograms/hyprland/hyprland.conf";
      ".config/hypr/hyprland.live.conf".source = "/home/${config.preferences.user.name}/.config-nixos/wrappedPrograms/hyprland/hyprland.live.conf";
      ".config/hypr/hyprland.lua".source = "/home/${config.preferences.user.name}/.config-nixos/wrappedPrograms/hyprland/hyprland.lua";
      ".config/hypr/hyprpaper.conf".source = "/home/${config.preferences.user.name}/.config-nixos/wrappedPrograms/hyprland/hyprpaper.conf";
    };

    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
      withUWSM = false;
    };

    # DMS wallpaper rotation (every 30 min).
    systemd.user.services.dms-wallpaper-rotate = {
      description = "Rotate DMS wallpaper";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.dux-shell}/bin/dms ipc call wallpaper next";
      };
    };

    systemd.user.timers.dms-wallpaper-rotate = {
      description = "Rotate DMS wallpaper every 30 minutes";
      wantedBy = ["timers.target"];
      timerConfig = {
        OnBootSec = "2min";
        OnUnitActiveSec = "30min";
        Persistent = true;
      };
    };

    services = {
      # Hyprland needs a display manager (or a manual session). tuigreet is
      # a small TUI greeter that also supports the PAM fingerprint module.
      greetd = {
        enable = true;
        # tuigreet is a text greeter; keep boot messages off the VT.
        useTextGreeter = true;
        settings.default_session = {
          # Use the upstream Hyprland session wrapper so the login environment
          # and systemd user session are set up correctly.
          command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --greeting \"labyrinth\" --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --cmd ${config.programs.hyprland.package}/bin/start-hyprland";
          user = "greeter";
        };
      };

      # EurKey for Wayland and for the virtual console.
      xserver.xkb = {
        layout = "eu";
        variant = "";
      };

      gvfs.enable = true;
    };

    fonts = {
      packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        nerd-fonts.geist-mono
        nerd-fonts.caskaydia-cove
        nerd-fonts.symbols-only
        ubuntu-sans
        cm_unicode
        corefonts
        unifont
        noto-fonts
        noto-fonts-color-emoji
        liberation_ttf
        font-awesome
      ];

      fontconfig.defaultFonts = {
        serif = ["Ubuntu Sans"];
        sansSerif = ["Ubuntu Sans"];
        monospace = ["JetBrainsMono Nerd Font"];
        emoji = ["Noto Color Emoji"];
      };
    };

    environment = {
      # System fallback.
      etc."xdg/hypr/hyprland.conf".source = ../../wrappedPrograms/hyprland/hyprland.conf;

      sessionVariables = {
        NIXOS_OZONE_WL = "1";
        MOZ_ENABLE_WAYLAND = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
      };

      systemPackages = [
        selfpkgs.alacritty
        selfpkgs.lf
        selfpkgs.git
        selfpkgs.screenshot
        pkgs.dux-shell
        pkgs.quickshell
        selfpkgs.mako

        pkgs.kitty
        pkgs.hyprpaper
        pkgs.hyprshot
        pkgs.fuzzel
        pkgs.networkmanagerapplet
        pkgs.pcmanfm
        pkgs.capitaine-cursors
        pkgs.bibata-cursors
        pkgs.brightnessctl
        pkgs.imv
        pkgs.playerctl
        pkgs.gpu-screen-recorder
        pkgs.grim
        pkgs.slurp
        pkgs.wl-clipboard
        pkgs.wl-clip-persist
        pkgs.swappy
        pkgs.satty
        pkgs.libnotify
        pkgs.swaybg
        pkgs.xdg-utils
        pkgs.glib.bin
        pkgs.wdisplays
        pkgs.wl-mirror
        pkgs.sioyek
        pkgs.pavucontrol
      ];
    };

    time.timeZone = "America/Bogota";

    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      # 24-hour clock and Monday-first week, as in Great Britain.
      LC_TIME = "en_GB.UTF-8";
    };

    console.useXkbConfig = true;

    xdg.portal.extraPortals = [pkgs.xdg-desktop-portal-gtk];

    security.polkit.enable = true;
  };
}
