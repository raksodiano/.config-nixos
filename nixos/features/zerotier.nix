{
  flake.nixosModules.zerotier = {pkgs, ...}: {
    services.zerotierone = {
      enable = true;
      # Join your network after the first rebuild with:
      #   sudo zerotier-cli join <network-id>
      joinNetworks = [];
    };

    environment.systemPackages = [pkgs.zerotierone];
  };
}
