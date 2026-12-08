{self, ...}: {
  flake.nixosModules.gnome = {
    pkgs,
    lib,
    config,
    ...
  }: {
    imports = [
      self.nixosModules.gtk
      self.nixosModules.pipewire
    ];

    services.desktopManager.gnome = {
      enable = true;
      extraGSettingsOverrides = ''
        [org.gnome.desktop.input-sources]
        sources=[('xkb', 'eu')]
      '';
    };

    # IBus EurKEY overlay removed: it changed GNOME closure and prevented cached binaries.

    # Set monitor scale to 100% for GDM and the user session.
    environment.etc."xdg/monitors.xml".text = ''
      <monitors version="2">
        <configuration>
          <layoutmode>logical</layoutmode>
          <logicalmonitor>
            <x>0</x>
            <y>0</y>
            <scale>1</scale>
            <primary>yes</primary>
            <monitor>
              <monitorspec>
                <connector>eDP-1</connector>
                <vendor>AUO</vendor>
                <product>0x103d</product>
                <serial>0x00000000</serial>
              </monitorspec>
              <mode>
                <width>1920</width>
                <height>1080</height>
                <rate>60.006</rate>
              </mode>
            </monitor>
          </logicalmonitor>
        </configuration>
      </monitors>
    '';
    hjem.users.${config.preferences.user.name}.xdg.config.files."monitors.xml".text =
      config.environment.etc."xdg/monitors.xml".text;

    services.displayManager.gdm = {
      enable = true;
    };

    # Disable background indexers and app factories.
    systemd.user.services."tracker-store.service".enable = false;
    systemd.user.services."tracker-miner-fs.service".enable = false;
    systemd.user.services."tracker-miner-fs-3.service".enable = false;
    systemd.user.services."tracker-miner-rss.service".enable = false;
    systemd.user.services."tracker-extract.service".enable = false;
    systemd.user.services."evolution-addressbook-factory.service".enable = false;
    systemd.user.services."evolution-calendar-factory.service".enable = false;
    systemd.user.services."evolution-source-registry.service".enable = false;
    systemd.user.services."goa-identity.service".enable = false;
    systemd.user.services."goa-daemon.service".enable = false;
    systemd.user.services."gnome-software.service".enable = false;

    # Basic desktop settings and extensions.
    programs.dconf.enable = true;
    programs.dconf.profiles.user.databases = [
      {
        lockAll = false;
        settings = {
          "org/gnome/desktop/interface" = {
            enable-animations = false;
            text-scaling-factor = 1.0;
            show-battery-percentage = lib.gvariant.mkBoolean true;
            color-scheme = "prefer-dark";
            gtk-theme = "Adwaita";
            icon-theme = "Adwaita";
            cursor-theme = "capitaine-cursors";
            cursor-size = lib.gvariant.mkInt32 24;
          };
          "org/gnome/desktop/peripherals/mouse" = {
            natural-scroll = false;
          };
          "org/gnome/desktop/peripherals/touchpad" = {
            natural-scroll = false;
          };
          "org/gnome/desktop/input-sources" = {
            sources = with lib.gvariant; [
              (mkTuple ["xkb" "eu"])
            ];
            mru-sources = with lib.gvariant; [
              (mkTuple ["xkb" "eu"])
            ];
            current = lib.gvariant.mkUint32 0;
          };
          "org/gnome/nautilus/preferences" = {
            default-sort-order = "type";
          };
          "org/gnome/shell" = {
            enabled-extensions = [
              "appindicatorsupport@rgcjonas.gmail.com"
              "quick-dns@nolune"
              "Vitals@CoreCoding.com"
            ];
          };
        };
        locks = [
          "/org/gnome/desktop/input-sources/sources"
        ];
      }
    ];

    environment.systemPackages = with pkgs; [
      gnome-control-center
      nautilus
      gnome-terminal
      gnome-text-editor
      evince
      file-roller
      gnome-keyring
      seahorse
      gnomeExtensions.appindicator
      gnomeExtensions.quick-dns
      gnomeExtensions.vitals
      pkgs.adwaita-icon-theme
    ];

  };
}
