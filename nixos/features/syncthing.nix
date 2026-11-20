{
  flake.nixosModules.syncthing = {
    services.syncthing = {
      enable = true;
      user = "raksodiano";
      group = "users";
      configDir = "/home/raksodiano/.local/state/syncthing";
      dataDir = "/home/raksodiano/.local/state/syncthing";
      # Open only required sync/discovery ports in the firewall.
      openDefaultPorts = true;
    };
  };
}
