{
  flake.nixosModules.gtk = {
    pkgs,
    ...
  }: let
    cursor-theme-name = "capitaine-cursors";
    cursor-theme-size = 24;

    gtksettings = ''
      [Settings]
      gtk-theme-name = Adwaita
      gtk-icon-theme-name = Adwaita
      gtk-cursor-theme-name = ${cursor-theme-name}
      gtk-cursor-theme-size = ${toString cursor-theme-size}
    '';
  in {
    environment = {
      etc = {
        "xdg/gtk-3.0/settings.ini".text = gtksettings;
        "xdg/gtk-4.0/settings.ini".text = gtksettings;
      };
    };

    xdg.icons.fallbackCursorThemes = [ cursor-theme-name ];

    environment.variables = {
      GTK_THEME = "Adwaita";
      XCURSOR_THEME = cursor-theme-name;
      XCURSOR_SIZE = toString cursor-theme-size;
    };

    environment.systemPackages = [
      pkgs.capitaine-cursors
      pkgs.gtk3
      pkgs.gtk4
    ];
  };
}
