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
      selfpkgs.noctalia-shell
      selfpkgs.lf
      selfpkgs.git
      selfpkgs.screenshot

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
      pkgs.fuzzel
      pkgs.libnotify
      pkgs.swaybg
      pkgs.xwayland-satellite
      pkgs.usbutils
      pkgs.pciutils
      pkgs.lm_sensors
      pkgs.swayidle
      pkgs.xdg-utils
      pkgs.glib.bin
      pkgs.wdisplays
      pkgs.wl-mirror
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
      # 24-hour clock and Monday-first week, as in Great Britain.
      LC_TIME = "en_GB.UTF-8";
    };

    # EurKEY layout for desktop and console.
    # extraLayouts registers "eu" in XKB rules and sets XKB_CONFIG_ROOT.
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

    xdg.portal.extraPortals = [pkgs.xdg-desktop-portal-gtk];

    security.polkit.enable = true;
    services.gvfs.enable = true;
  };
}
