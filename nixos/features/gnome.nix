{self, ...}: {
  flake.nixosModules.gnome = {
    pkgs,
    lib,
    config,
    inputs,
    ...
  }: {
    # Use GNOME packages from nixos-25.11 (stable).
    nixpkgs.overlays = lib.mkAfter [
      (final: prev: let
        spkgs = inputs.nixpkgs-stable.legacyPackages.${prev.stdenv.hostPlatform.system};
      in {
        inherit
          (spkgs)
          gnome-shell
          gnome-control-center
          gnome-session
          gnome-settings-daemon
          gnome-keyring
          gnome-terminal
          gnome-text-editor
          mutter
          gdm
          nautilus
          evince
          file-roller
          seahorse
          ;
      })
    ];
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

    # Register the missing IBus engine for the EurKEY layout.
    nixpkgs.overlays = lib.mkAfter [
      (final: prev: {
        ibus = prev.ibus.overrideAttrs (old: {
          postInstall =
            (old.postInstall or "")
            + ''
              install -Dm644 ${prev.writeText "ibus-eurkey.xml" ''
                <?xml version="1.0" encoding="utf-8"?>
                <component>
                    <name>org.freedesktop.IBus.EurKEY</name>
                    <description>EurKEY (US)</description>
                    <exec>${prev.ibus}/libexec/ibus-engine-simple</exec>
                    <version>1.0</version>
                    <author>NixOS</author>
                    <license>GPL</license>
                    <homepage>https://eurkey.steffen.bruentjen.eu</homepage>
                    <textdomain>ibus</textdomain>
                    <engines>
                        <engine>
                            <name>xkb:eu::eng</name>
                            <language>en</language>
                            <license>GPL</license>
                            <author>NixOS</author>
                            <layout>eu</layout>
                            <longname>EurKEY (US)</longname>
                            <description>EurKEY (US)</description>
                            <icon>ibus-keyboard</icon>
                            <rank>50</rank>
                        </engine>
                    </engines>
                </component>
              ''} "$out/share/ibus/component/eurkey.xml"
            '';
        });
      })
    ];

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
            show-battery-percentage = true;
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
          "org/gnome/shell" = {
            enabled-extensions = [
              "appindicatorsupport@gnome-shell-extensions.gcampax.github.com"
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
    ];

  };
}
