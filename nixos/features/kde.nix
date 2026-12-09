{self, ...}: {
  flake.nixosModules.kde = {
    pkgs,
    config,
    ...
  }: let
    selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    user = config.preferences.user.name;
  in {
    imports = [
      self.nixosModules.gtk
      self.nixosModules.pipewire
      self.nixosModules.browser
      self.nixosModules.tmux
    ];

    services.desktopManager.plasma6.enable = true;

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      theme = "breeze";
    };

    environment.systemPackages = [
      selfpkgs.alacritty
      selfpkgs.git
      selfpkgs.screenshot

      pkgs.brightnessctl
      pkgs.imv
      pkgs.playerctl
      pkgs.gpu-screen-recorder
      pkgs.grim
      pkgs.slurp
      pkgs.wl-clipboard
      pkgs.swappy
      pkgs.satty
      pkgs.libnotify
      pkgs.usbutils
      pkgs.pciutils
      pkgs.lm_sensors
      pkgs.xdg-utils
      pkgs.glib.bin
    ];

    fonts.packages = with pkgs; [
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
    ];

    fonts.fontconfig.defaultFonts = {
      serif = ["Ubuntu Sans"];
      sansSerif = ["Ubuntu Sans"];
      monospace = ["JetBrainsMono Nerd Font"];
      emoji = ["Noto Color Emoji"];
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

    # EurKEY layout for desktop and console.
    services.xserver.xkb = {
      layout = "eu";
      variant = "";
      extraLayouts.eu = {
        description = "EurKEY (US)";
        languages = ["eng"];
      };
    };
    console.useXkbConfig = true;

    # KDE/Plasma user defaults: EurKEY, dark theme, 100% display scale.
    hjem.users.${user}.xdg.config.files = {
      "kxkbrc".text = ''
        [Layout]
        LayoutList=eu
        Use=true
      '';

      "kcminputrc".text = ''
        [Keyboard]
        NumLock=0
      '';

      # Embed the full BreezeDark color scheme so Qt/KDE apps don't depend on
      # name lookup (works around color-scheme resolution issues).
      "kdeglobals".text =
        builtins.readFile "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors"
        + ''

          [Icons]
          Theme=breeze-dark

          [KDE]
          LookAndFeelPackage=org.kde.breezedark.desktop
          AnimationDurationFactor=0
          widgetStyle=Breeze
        '';

      "plasmarc".text = ''
        [Theme]
        name=breeze-dark
      '';

      "ksplashrc".text = ''
        [KSplash]
        Theme=org.kde.breezedark.desktop
      '';

      "gtk-3.0/settings.ini".text = ''
        [Settings]
        gtk-theme-name=Breeze-Dark
        gtk-icon-theme-name=breeze-dark
        gtk-cursor-theme-name=breeze_cursors
        gtk-cursor-theme-size=24
        gtk-application-prefer-dark-theme=1
      '';

      "gtk-4.0/settings.ini".text = ''
        [Settings]
        gtk-theme-name=Breeze-Dark
        gtk-icon-theme-name=breeze-dark
        gtk-cursor-theme-name=breeze_cursors
        gtk-cursor-theme-size=24
        gtk-application-prefer-dark-theme=1
      '';
    };

    # Apply dark theme and 100% scale on login (Plasma may ignore static files
    # when it already has a session state).
    systemd.user.services.plasma-defaults = {
      description = "Apply Plasma defaults (dark theme, 100% scale)";
      wantedBy = ["graphical-session.target"];
      after = ["graphical-session.target" "plasma-plasmashell.service"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = pkgs.writeShellScript "plasma-defaults" ''
          sleep 3
          ${pkgs.kdePackages.plasma-workspace}/bin/plasma-apply-lookandfeel -a org.kde.breezedark.desktop || true
          ${pkgs.kdePackages.plasma-workspace}/bin/plasma-apply-colorscheme BreezeDark || true
          ${pkgs.kdePackages.plasma-workspace}/bin/plasma-apply-desktoptheme breeze-dark || true
          ${pkgs.kdePackages.plasma-workspace}/bin/plasma-apply-cursortheme breeze_cursors || true
          ${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor output.eDP-1.scale.1 || true
        '';
      };
    };

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      MOZ_ENABLE_WAYLAND = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
    };

    qt = {
      enable = true;
      platformTheme = "kde";
    };

    # Needed so Qt/KDE platform theme can find BreezeDark color schemes.
    environment.pathsToLink = ["/share/color-schemes"];

    security.polkit.enable = true;
    services.gvfs.enable = true;
  };
}
