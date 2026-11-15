{
  flake.nixosModules.messaging = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.telegram-desktop
      pkgs.profanity     # XMPP client (terminal)
      pkgs.slack
      pkgs.thunderbird   # mail/calendar
    ];
  };
}
