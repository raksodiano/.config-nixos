{
  flake.nixosModules.gtk = {
    pkgs,
    lib,
    ...
  }: let
    theme-name = "Adwaita-dark";
    icon-theme-name = "Papirus-Dark";

    gtksettings = ''
      [Settings]
      gtk-icon-theme-name = ${icon-theme-name}
      gtk-theme-name = ${theme-name}
    '';
  in {
    environment = {
      etc = {
        "xdg/gtk-3.0/settings.ini".text = gtksettings;
        "xdg/gtk-4.0/settings.ini".text = gtksettings;
      };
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
                };
              };
            }
          ];
        };
      };
    };

    environment.systemPackages = [
      pkgs.adwaita-icon-theme
      pkgs.hicolor-icon-theme
      pkgs.tango-icon-theme
      pkgs.papirus-icon-theme
      pkgs.gnome-themes-extra

      pkgs.gtk3
      pkgs.gtk4
    ];
  };
}
