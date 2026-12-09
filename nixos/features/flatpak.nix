{
  flake.nixosModules.flatpak = {pkgs, ...}: {
    services.flatpak.enable = true;

    # Ensure Flathub is always available as a system remote.
    system.activationScripts.flatpakFlathub.text = ''
      ${pkgs.flatpak}/bin/flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    '';

    # Install/update RustDesk from Flathub during activation.
    # Warn only if offline.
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
