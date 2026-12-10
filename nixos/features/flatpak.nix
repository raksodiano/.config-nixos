{
  flake.nixosModules.flatpak = {pkgs, ...}: {
    services.flatpak.enable = true;

    # Add Flathub remote automatically when network is available.
    systemd.services.flatpak-add-flathub = {
      description = "Add Flathub Flatpak remote";
      wants = ["network-online.target"];
      after = ["network-online.target"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.flatpak}/bin/flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo";
        Restart = "on-failure";
        RestartSec = "10s";
        RemainAfterExit = true;
      };
    };

    # Install/update RustDesk from Flathub.
    # Warn if offline.
    system.activationScripts.rustdeskFlathub = {
      text = ''
        if ! ${pkgs.flatpak}/bin/flatpak install --system -y --noninteractive --or-update flathub com.rustdesk.RustDesk; then
          echo "warning: could not install/update RustDesk from Flathub" >&2
        fi
      '';
    };

    environment.systemPackages = [
      pkgs.flatpak
    ];
  };
}
