{
  flake.nixosModules.tailscale = {
    pkgs,
    config,
    ...
  }: {
    services.tailscale = {
      enable = true;
      openFirewall = true;
      # Use exit nodes and subnet routes.
      useRoutingFeatures = "client";
      # Allow main user to control Tailscale.
      extraSetFlags = ["--operator=${config.preferences.user.name}"];
    };

    networking.firewall.trustedInterfaces = ["tailscale0"];

    environment.systemPackages = [pkgs.tailscale pkgs.jq];
  };
}
