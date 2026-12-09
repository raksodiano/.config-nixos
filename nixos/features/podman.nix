{
  flake.nixosModules.podman = {pkgs, ...}: {
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings = {
        dns_enabled = true;
      };
    };

    # Docker-compatible socket. Group is needed by general.nix.
    users.groups.docker = {};

    environment.systemPackages = with pkgs; [
      podman-compose
      podlet
      lazydocker
    ];
  };
}
