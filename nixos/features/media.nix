{
  flake.nixosModules.media = {
    pkgs,
    config,
    inputs,
    ...
  }: let
    user = config.preferences.user.name;
    spkgs = inputs.nixpkgs-stable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    # Run MPD as the main user for ~/Music access.
    # MPD is disabled by default.
    # Enable it manually when needed.
    services.mpd = {
      enable = false;
      inherit user;
      group = "users";
      dataDir = "/home/${user}/.local/share/mpd";
      startWhenNeeded = false;

      settings = {
        music_directory = "/home/${user}/Music";
        playlist_directory = "/home/${user}/.local/share/mpd/playlists";
        db_file = "/home/${user}/.local/share/mpd/tag_cache";
        bind_to_address = "127.0.0.1";
        port = 6600;

        auto_update = true;
        restore_paused = true;

        audio_output = [
          {
            type = "pulse";
            name = "PipeWire";
          }
        ];
      };
    };

    systemd.tmpfiles.rules = [
      "d /home/${user}/Music 0755 ${user} users -"
      "d /home/${user}/.local/share/mpd 0700 ${user} users -"
      "d /home/${user}/.local/share/mpd/playlists 0700 ${user} users -"
    ];

    systemd.user.services.mpd-mpris = {
      description = "MPRIS bridge for MPD";
      serviceConfig = {
        ExecStart = "${pkgs.mpd-mpris}/bin/mpd-mpris";
        Restart = "on-failure";
        Environment = [
          "MPD_HOST=127.0.0.1"
          "MPD_PORT=6600"
        ];
      };
    };

    environment.systemPackages = [
      pkgs.mpv
      pkgs.mpc
      pkgs.mpd-mpris
      pkgs.playerctl
      pkgs.cliamp # terminal music player inspired by Winamp
      spkgs.calibre # ebook library and conversion
    ];
  };
}
