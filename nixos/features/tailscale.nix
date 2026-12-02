{
  flake.nixosModules.tailscale = {
    pkgs,
    config,
    ...
  }: {
    services.tailscale = {
      enable = true;
      openFirewall = true;
      # "client" allows using exit nodes and subnet routes advertised by other nodes.
      useRoutingFeatures = "client";
      # Let the main user control Tailscale from Noctalia/CLI without sudo.
      extraSetFlags = ["--operator=${config.preferences.user.name}"];
    };

    networking.firewall.trustedInterfaces = ["tailscale0"];

    environment.systemPackages = [pkgs.tailscale pkgs.jq];
  };
}
