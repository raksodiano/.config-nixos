{
  # Password tools (pass, KeePassXC).
  flake.nixosModules.passwordStore = {pkgs, ...}: {
    environment.systemPackages = [
      (pkgs.pass.withExtensions (exts: [exts.pass-otp]))
      pkgs.passff-host
      pkgs.gpg-tui
      pkgs.keepassxc
    ];
  };
}
