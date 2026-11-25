{
  flake.nixosModules.remote = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.rustdesk
      pkgs.lazyssh
    ];
  };
}
