{self, ...}: {
  flake.nixosModules.dwl = {pkgs, config, inputs, ...}: let
    unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    dwlPkg = (pkgs.dwl.override {
      configH = ./dwl-config.h;
    }).overrideAttrs (old: {
      patches = old.patches or [] ++ [ ./dwl-ipc.patch ];
    });
  in {
    environment.systemPackages = with pkgs; [
      dwlPkg
      (unstable.dwlb.override {
        configH = ./dwlb-config.h;
      })

      self.packages.${pkgs.stdenv.hostPlatform.system}.alacritty
      waybar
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

    hjem.users.${config.preferences.user.name} = {
      xdg.config.files."waybar/config.jsonc".source = ./waybar-config.jsonc;
      xdg.config.files."waybar/style.css".source = ./waybar-style.css;
    };

    systemd.user.targets.dwl-session = {
      description = "dwl compositor session";
      documentation = [ "man:systemd.special(7)" ];
      bindsTo = [ "graphical-session.target" ];
      wants = [ "graphical-session-pre.target" ];
      after = [ "graphical-session-pre.target" ];
    };

    environment.etc."xdg/dwl-session" = {
      text = ''
        #!${pkgs.runtimeShell}
        export XDG_CURRENT_DESKTOP=dwl
        systemctl --user import-environment DISPLAY WAYLAND_DISPLAY
        systemctl --user start dwl-session.target
        exec ${dwlPkg}/bin/dwl -s 'waybar <&-'
      '';
      mode = "0755";
    };

    services.displayManager.sessionPackages = let
      dwlDesktop = pkgs.writeTextFile {
        name = "dwl-desktop-entry";
        destination = "/share/wayland-sessions/dwl.desktop";
        text = ''
          [Desktop Entry]
          Name=dwl
          Comment=Dynamic window manager for Wayland
          Exec=/etc/xdg/dwl-session
          Type=Application
        '';
      };
      dwlSession = pkgs.symlinkJoin {
        name = "dwl-session";
        paths = [ dwlDesktop ];
        passthru.providedSessions = [ "dwl" ];
      };
    in
      [ dwlSession ];

    xdg.portal.config.dwl.default = pkgs.lib.mkDefault [
      "wlr"
      "gtk"
    ];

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
