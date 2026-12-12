{self, ...}: {
  flake.nixosModules.niri = {
    pkgs,
    config,
    ...
  }: let
    selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
  in {
    programs.niri = {
      enable = true;
      package = selfpkgs.niri;
      useNautilus = false;
    };

    # TUI greeter for Niri sessions.
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --greeting \"labyrinth\" --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --cmd ${selfpkgs.niri}/bin/niri-session";
        user = "greeter";
      };
    };

    environment.systemPackages = [
      selfpkgs.noctalia-shell
      selfpkgs.lf
      selfpkgs.screenshot

      pkgs.pcmanfm
      pkgs.brightnessctl
      pkgs.playerctl
      pkgs.gpu-screen-recorder
      pkgs.grim
      pkgs.slurp
      pkgs.swappy
      pkgs.satty
      pkgs.fuzzel
      pkgs.swaybg
      pkgs.xwayland-satellite
      pkgs.swayidle
      pkgs.wdisplays
      pkgs.wl-mirror
    ];

    xdg.portal.extraPortals = [pkgs.xdg-desktop-portal-gtk];
  };
}
