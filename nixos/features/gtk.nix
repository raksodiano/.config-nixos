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
      gtk-icon-theme-name = Papirus-Dark
      gtk-cursor-theme-name = ${cursor-theme-name}
      gtk-cursor-theme-size = ${toString cursor-theme-size}
      gtk-application-prefer-dark-theme = 1
    '';
  in {
    environment = {
      etc = {
        "xdg/gtk-3.0/settings.ini".text = gtksettings;
        "xdg/gtk-4.0/settings.ini".text = gtksettings;
      };
    };

    xdg.icons.fallbackCursorThemes = [cursor-theme-name];

    environment.variables = {
      XCURSOR_THEME = cursor-theme-name;
      XCURSOR_SIZE = toString cursor-theme-size;
    };

    environment.systemPackages = with pkgs; [
      adwaita-icon-theme
      papirus-icon-theme
      gnome-themes-extra
      hicolor-icon-theme
      capitaine-cursors
      gtk3
      gtk4
    ];
  };
}
