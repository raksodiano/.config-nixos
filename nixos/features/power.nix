{
  flake.nixosModules.power = {pkgs, ...}: {
    # power-profiles-daemon for desktop integration.
    # TLP conflicts with power-profiles-daemon.
    services.power-profiles-daemon.enable = true;

    # Intel thermal management.
    services.thermald.enable = true;
    services.throttled.enable = true;

    services.upower.enable = true;
    services.fwupd.enable = true;

    environment.systemPackages = with pkgs; [
      powertop
      upower
      fwupd
    ];
  };
}
