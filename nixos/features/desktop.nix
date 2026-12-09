{self, ...}: {
  flake.nixosModules.desktop = {
    pkgs,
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

    environment.systemPackages = [
      selfpkgs.alacritty
      selfpkgs.git

      pkgs.capitaine-cursors
      pkgs.bibata-cursors
      pkgs.imv
      pkgs.wl-clipboard
      pkgs.wl-clip-persist
      pkgs.libnotify
      pkgs.usbutils
      pkgs.pciutils
      pkgs.lm_sensors
      pkgs.xdg-utils
      pkgs.glib.bin
      pkgs.sioyek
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
      # 24-hour clock, Monday-first week.
      LC_TIME = "en_GB.UTF-8";
    };

    # EurKEY keyboard layout.
    # Register EurKEY layout.
    services.xserver.xkb = {
      layout = "eu";
      variant = "";
      extraLayouts.eu = {
        description = "EurKEY (US)";
        languages = ["eng"];
      };
    };
    console.useXkbConfig = true;

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      MOZ_ENABLE_WAYLAND = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
    };

    security.polkit.enable = true;
    services.gvfs.enable = true;
  };
}
