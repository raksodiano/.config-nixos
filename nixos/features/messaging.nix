{
  flake.nixosModules.messaging = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.telegram-desktop
      pkgs.slack
      pkgs.thunderbird   # mail/calendar
    ];
  };
}
