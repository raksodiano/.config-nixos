{
  flake.nixosModules.podman = {pkgs, ...}: {
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings = {
        dns_enabled = true;
      };
    };

    # dockerCompat creates a docker-compatible socket. The group is declared
    # here because the main user is added to it in general.nix.
    users.groups.docker = {};

    environment.systemPackages = with pkgs; [
      podman
      podman-compose
      podlet
      lazydocker
    ];
  };
}
