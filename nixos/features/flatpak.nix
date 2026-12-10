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

    # Install/update RustDesk from Flathub automatically when network is available.
    systemd.services.flatpak-install-rustdesk = {
      description = "Install/update RustDesk Flatpak from Flathub";
      wants = ["network-online.target" "flatpak-add-flathub.service"];
      after = ["network-online.target" "flatpak-add-flathub.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.flatpak}/bin/flatpak install --system -y --noninteractive --or-update flathub com.rustdesk.RustDesk";
        Restart = "on-failure";
        RestartSec = "30s";
        RemainAfterExit = true;
      };
    };

    environment.systemPackages = [
      pkgs.flatpak
    ];
  };
}
