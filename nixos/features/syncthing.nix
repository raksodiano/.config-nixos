{
  flake.nixosModules.syncthing = {
    services.syncthing = {
      enable = true;
      user = "raksodiano";
      group = "users";
      configDir = "/home/raksodiano/.local/state/syncthing";
      dataDir = "/home/raksodiano/.local/state/syncthing";

      # Keep default sync ports open for initial connectivity.
      openDefaultPorts = true;

      # Bind GUI to localhost only.
      guiAddress = "127.0.0.1:8384";

      # Disable usage reporting.
      settings.options.urAccepted = -1;

      # Manage only declared folders.
      overrideFolders = true;
      settings.folders."Org" = {
        # Share only this directory.
        path = "/home/raksodiano/Org";
      };
    };
  };
}
