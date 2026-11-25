{
  # pass with pass-otp; store in ~/.password-store; passff host included.
  flake.nixosModules.passwordStore = {pkgs, ...}: {
    environment.systemPackages = [
      (pkgs.pass.withExtensions (exts: [exts.pass-otp]))
      pkgs.qtpass
      pkgs.passff-host
      pkgs.gpg-tui
    ];
  };
}
