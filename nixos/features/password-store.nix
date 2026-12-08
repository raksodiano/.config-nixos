{
  # pass with pass-otp; store in ~/.password-store; passff host included.
  # KeePassXC as a GUI password manager with browser integration.
  flake.nixosModules.passwordStore = {pkgs, ...}: {
    environment.systemPackages = [
      (pkgs.pass.withExtensions (exts: [exts.pass-otp]))
      pkgs.ripasso-cursive
      pkgs.passff-host
      pkgs.gpg-tui
      pkgs.keepassxc
    ];
  };
}
