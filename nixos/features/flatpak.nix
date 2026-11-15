{
  flake.nixosModules.flatpak = {pkgs, ...}: {
    services.flatpak.enable = true;

    environment.systemPackages = [
      pkgs.flatpak
    ];
  };
}
