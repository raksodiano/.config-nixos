{
  flake.nixosModules.syncthing = {pkgs, ...}: {
    services.syncthing = {
      enable = true;
      user = "raksodiano";
      group = "users";
      configDir = "/home/raksodiano/.local/state/syncthing";
      dataDir = "/home/raksodiano/.local/state/syncthing";

      # Open default sync ports.
      openDefaultPorts = true;

      # Bind GUI to localhost.
      guiAddress = "127.0.0.1:8384";

      # Disable usage reporting.
      settings.options.urAccepted = -1;

      # Keep GUI device/folder changes.
      overrideFolders = false;
      overrideDevices = false;
    };
  };
}
