{
  flake.nixosModules.syncthing = {pkgs, ...}: {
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

      # Keep GUI/manual device and folder changes across rebuilds.
      overrideFolders = false;
      overrideDevices = false;
      settings.folders."Org" = {
        # Share only this directory.
        path = "/home/raksodiano/Org";
      };
    };

    environment.systemPackages = [pkgs.syncthingtray];

    # Tray icon for the running Syncthing instance. Noctalia's tray widget
    # displays it in the bar.
    systemd.user.services.syncthingtray = {
      description = "Syncthing Tray";
      wantedBy = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      after = ["graphical-session.target"];
      serviceConfig = {
        ExecStart = "${pkgs.syncthingtray}/bin/syncthingtray --wait";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
  };
}
