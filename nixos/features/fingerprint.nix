{
  flake.nixosModules.fingerprint = {
    pkgs,
    lib,
    ...
  }: {
    services.fprintd.enable = true;

    # Enable fingerprint auth, but let GDM override login when needed.
    security.pam.services.sudo.fprintAuth = lib.mkDefault true;
    security.pam.services.login.fprintAuth = lib.mkDefault true;
    security.pam.services.greetd.fprintAuth = lib.mkDefault true;

    environment.systemPackages = [pkgs.fprintd];
  };
}
