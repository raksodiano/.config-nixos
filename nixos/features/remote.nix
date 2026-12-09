{
  flake.nixosModules.remote = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.lazyssh
    ];
  };
}
