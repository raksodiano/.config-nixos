{
  flake.nixosModules.gtk = {
    pkgs,
    lib,
    ...
  }: let
    theme-name = "Gruvbox-Green-Dark-Medium";
    theme-package = pkgs.gruvbox-gtk-theme.override {
      colorVariants = ["dark"];
      sizeVariants = ["standard"];
      themeVariants = ["green"];
      tweakVariants = ["medium" "macos"];
    };

    icon-theme-package = pkgs.gruvbox-plus-icons;
    icon-theme-name = "Gruvbox-Plus-Dark";

    cursor-theme-name = "capitaine-cursors";
    cursor-theme-size = 24;

    gtksettings = ''
      [Settings]
      gtk-icon-theme-name = ${icon-theme-name}
      gtk-theme-name = ${theme-name}
      gtk-cursor-theme-name = ${cursor-theme-name}
      gtk-cursor-theme-size = ${toString cursor-theme-size}
    '';
  in {
    environment = {
      etc = {
        "xdg/gtk-3.0/settings.ini".text = gtksettings;
        "xdg/gtk-4.0/settings.ini".text = gtksettings;
        "xdg/icons/default/index.theme".text = ''
          [Icon Theme]
          Inherits=${cursor-theme-name}
        '';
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

    environment.systemPackages = [
      theme-package
      icon-theme-package

      pkgs.gtk3
      pkgs.gtk4
    ];
  };
}
