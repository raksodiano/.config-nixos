{
  flake.nixosModules.power = {pkgs, ...}: {
    # Desktop power profiles (KDE PowerDevil / other widgets) use power-profiles-daemon.
    # TLP is intentionally not enabled: it conflicts with PPD.
    services.power-profiles-daemon.enable = true;

    # Intel thermal daemon and the ThinkPad MSR throttling workaround.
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
