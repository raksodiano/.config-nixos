{
  flake.nixosModules.messaging = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.telegram-desktop
      pkgs.slack
    ];
  };
}
