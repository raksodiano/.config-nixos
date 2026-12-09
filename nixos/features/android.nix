{
  flake.nixosModules.android = {pkgs, ...}: {
    # Android debugging tools.
    environment.systemPackages = with pkgs; [
      android-tools
    ];
  };
}
