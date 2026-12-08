{
  flake.nixosModules.gtk = {
    pkgs,
    lib,
    ...
  }: let
    cursor-theme-size = 24;

    gtksettings = ''
      [Settings]
      gtk-theme-name = Adwaita
      gtk-icon-theme-name = Adwaita
      gtk-cursor-theme-size = ${toString cursor-theme-size}
    '';
  in {
    environment = {
      etc = {
        "xdg/gtk-3.0/settings.ini".text = gtksettings;
        "xdg/gtk-4.0/settings.ini".text = gtksettings;
      };
    };

    environment.variables = {
      GTK_THEME = "Adwaita";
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
                  color-scheme = "prefer-dark";
                  cursor-size = lib.gvariant.mkInt32 cursor-theme-size;
                };
              };
            }
          ];
        };
      };
    };

    environment.systemPackages = [
      pkgs.gtk3
      pkgs.gtk4
    ];
  };
}
