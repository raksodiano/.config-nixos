{
  flake.nixosModules.media = {pkgs, ...}: {
    # MPD runs as the main user so it can read ~/Music without exposing the
    # home directory to a system user. rmpc is the TUI client.
    services.mpd = {
      enable = true;
      user = "raksodiano";
      group = "users";
      dataDir = "/home/raksodiano/.local/share/mpd";
      startWhenNeeded = true;

      settings = {
        music_directory = "/home/raksodiano/Music";
        playlist_directory = "/home/raksodiano/.local/share/mpd/playlists";
        db_file = "/home/raksodiano/.local/share/mpd/tag_cache";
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
      "d /home/raksodiano/Music 0755 raksodiano users -"
      "d /home/raksodiano/.local/share/mpd 0700 raksodiano users -"
      "d /home/raksodiano/.local/share/mpd/playlists 0700 raksodiano users -"
    ];

    systemd.user.services.mpd-mpris = {
      description = "MPRIS bridge for MPD";
      wantedBy = ["default.target"];
      serviceConfig = {
        ExecStart = "${pkgs.mpd-mpris}/bin/mpd-mpris";
        Restart = "on-failure";
        Environment = [
          "MPD_HOST=127.0.0.1"
          "MPD_PORT=6600"
        ];
      };
    };

    environment.systemPackages = with pkgs; [
      mpv
      mpd
      mpc
      rmpc
      mpd-mpris
      playerctl
      calibre # ebook library and conversion
    ];
  };
}
