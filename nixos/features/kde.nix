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

      "kdeglobals".text = ''
        [General]
        ColorScheme=BreezeDark

        [KDE]
        LookAndFeelPackage=org.kde.breezedark.desktop
        AnimationDurationFactor=0
      '';

      # Force 100% scale on the internal panel (Plasma 6 / KScreen).
      "kscreenrc".text = ''
        [General]
        ScaleFactor=1
      '';
    };

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      MOZ_ENABLE_WAYLAND = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
    };

    security.polkit.enable = true;
    services.gvfs.enable = true;
  };
}
