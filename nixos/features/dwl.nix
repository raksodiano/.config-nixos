{self, ...}: {
  flake.nixosModules.dwl = {pkgs, inputs, ...}: let
    unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    # Base dwl session.
    programs.dwl = {
      enable = true;
      package = pkgs.dwl.override {
        configH = ./dwl-config.h;
      };
      extraSessionCommands = ''
        export XDG_CURRENT_DESKTOP=dwl
      '';
    };

    # Companion packages.
    environment.systemPackages = with pkgs; [
      (unstable.dwlb.override {
        configH = ./dwlb-config.h;
      })

      alacritty
      wofi
      bemenu
      mako
      swaybg
      swayidle
      swaylock
      grim
      slurp
      wl-clipboard
      swappy
      xwayland
      xdg-desktop-portal
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gtk
    ];

    # Extra session with dwlb bar.
    services.displayManager.sessionPackages =
      let
        dwlBarDesktop = pkgs.writeTextFile {
          name = "dwl-bar-desktop-entry";
          destination = "/share/wayland-sessions/dwl-bar.desktop";
          text = ''
            [Desktop Entry]
            Name=dwl (with dwlb)
            Comment=Dynamic window manager for Wayland with the dwlb bar
            Exec=/etc/xdg/dwl-bar-session
            Type=Application
          '';
        };

        dwlBarSession = pkgs.symlinkJoin {
          name = "dwl-bar-session";
          paths = [ dwlBarDesktop ];
          passthru.providedSessions = [ "dwl-bar" ];
        };
      in
      [ dwlBarSession ];

    environment.etc."xdg/dwl-bar-session" = {
      text = ''
        #!${pkgs.runtimeShell}
        export XDG_CURRENT_DESKTOP=dwl
        systemctl --user import-environment DISPLAY WAYLAND_DISPLAY
        systemctl --user start dwl-session.target
        exec ${pkgs.dwl}/bin/dwl -s 'dwlb'
      '';
      mode = "0755";
    };

    # Rotate wallpapers every 30 minutes from ~/Pictures/Wallpapers.
    systemd.user.services.dwl-wallpaper = {
      description = "Rotate wallpaper for dwl";
      wantedBy = [ "dwl-session.target" ];
      partOf = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = pkgs.writeShellScript "dwl-wallpaper" ''
          set -eu
          WALLDIR="$HOME/Pictures/Wallpapers"
          while true; do
            img=$(${pkgs.findutils}/bin/find "$WALLDIR" -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | ${pkgs.coreutils}/bin/shuf -n 1)
            if [ -n "$img" ]; then
              ${pkgs.procps}/bin/pkill -x swaybg 2>/dev/null || true
              ${pkgs.swaybg}/bin/swaybg -i "$img" -m fill &
            fi
            ${pkgs.coreutils}/bin/sleep 1800
          done
        '';
        Restart = "always";
      };
    };
  };
}
