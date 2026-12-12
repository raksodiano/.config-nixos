{
  flake.nixosModules.fingerprint = {pkgs, ...}: {
    services.fprintd.enable = true;

    # pam_fprintd is added by default to every service when fprintd is
    # enabled, but being explicit documents the intent.
    security.pam.services = {
      sudo.fprintAuth = true;
      login.fprintAuth = true;
      greetd.fprintAuth = true;
    };

    environment.systemPackages = [pkgs.fprintd];
  };
}
