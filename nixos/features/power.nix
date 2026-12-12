{
  flake.nixosModules.power = {pkgs, ...}: {
    # Power profile widget (desktop shell) talks to power-profiles-daemon.
    # TLP is intentionally not enabled: it conflicts with PPD.
    services = {
      power-profiles-daemon.enable = true;

      # Intel thermal daemon and the ThinkPad MSR throttling workaround.
      thermald.enable = true;
      throttled.enable = true;

      upower.enable = true;
      fwupd.enable = true;
    };

    environment.systemPackages = with pkgs; [
      powertop
      upower
      fwupd
    ];
  };
}
