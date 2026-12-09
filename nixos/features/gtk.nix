{
  flake.nixosModules.gtk = {
    pkgs,
    lib,
    ...
  }: let
    theme-name = "Breeze-Dark";
    icon-theme-name = "breeze-dark";
    cursor-theme-name = "breeze_cursors";
    cursor-theme-size = 24;

    gtksettings = ''
      [Settings]
      gtk-theme-name=${theme-name}
      gtk-icon-theme-name=${icon-theme-name}
      gtk-cursor-theme-name=${cursor-theme-name}
      gtk-cursor-theme-size=${toString cursor-theme-size}
      gtk-application-prefer-dark-theme=1
    '';
  in {
    environment = {
      etc = {
        "xdg/gtk-3.0/settings.ini".text = gtksettings;
        "xdg/gtk-4.0/settings.ini".text = gtksettings;
      };
    };

    environment.variables = {
      GTK_THEME = theme-name;
      XCURSOR_THEME = cursor-theme-name;
      XCURSOR_SIZE = toString cursor-theme-size;
    };

    programs.dconf = {
      enable = lib.mkDefault true;
      profiles = {
        user = {
          databases = [
            {
              lockAll = false;
              settings = {
                "org/gnome/desktop/interface" = {
                  gtk-theme = theme-name;
                  icon-theme = icon-theme-name;
                  color-scheme = "prefer-dark";
                  cursor-theme = cursor-theme-name;
                  cursor-size = lib.gvariant.mkInt32 cursor-theme-size;
                };
              };
            }
          ];
        };
      };
    };

    environment.systemPackages = with pkgs; [
      kdePackages.breeze
      kdePackages.breeze-gtk
      kdePackages.breeze-icons
      gtk3
      gtk4
    ];
  };
}
