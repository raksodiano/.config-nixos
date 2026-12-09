{
  flake.nixosModules.fingerprint = {
    pkgs,
    lib,
    ...
  }: {
    services.fprintd.enable = true;

    # Fingerprint auth (with GDM override).
    security.pam.services.sudo.fprintAuth = lib.mkDefault true;
    security.pam.services.login.fprintAuth = lib.mkDefault true;
    security.pam.services.greetd.fprintAuth = lib.mkDefault true;

    environment.systemPackages = [pkgs.fprintd];
  };
}
