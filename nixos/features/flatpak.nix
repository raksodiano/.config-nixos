{
  flake.nixosModules.flatpak = {pkgs, ...}: {
    services.flatpak.enable = true;

    # Add Flathub remote.
    # Warn if offline.
    system.activationScripts.flatpakFlathub.text = ''
      if ! ${pkgs.flatpak}/bin/flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo; then
        echo "warning: could not add Flathub remote" >&2
      fi
    '';

    # Install/update RustDesk from Flathub.
    # Warn if offline.
    system.activationScripts.rustdeskFlathub = {
      deps = ["flatpakFlathub"];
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
