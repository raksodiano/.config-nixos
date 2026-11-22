{
  inputs,
  self,
  ...
}: {
  perSystem = {pkgs, ...}: let
    inherit (pkgs) lib;

    # Vendor plugin files recursively; skip .webp thumbnails. Binary assets
    # are copied from the source path because constructFiles content must be UTF-8.
    isBinary = name: builtins.match ".*\\.(png|jpg|jpeg|gif|ico|woff2?|ttf|otf)" name != null;
    pluginEntries = dir: prefix:
      lib.concatLists (lib.mapAttrsToList (name: type:
        if type == "directory"
        then pluginEntries (dir + "/${name}") "${prefix}/${name}"
        else if builtins.match ".*\\.webp" name != null
        then []
        else [{
          name = "plugin-${lib.replaceStrings ["/" "."] ["-" "-"] "${prefix}/${name}"}";
          value = {
            output = "out";
            relPath = "noctalia/plugins/${prefix}/${name}";
          } // (
            if isBinary name
            then {
              content = "";
              passAsContent = true;
              builder = "cp ${dir + "/${name}"} \"$2\"";
            }
            else {
              content = builtins.readFile (dir + "/${name}");
            }
          );
        }]
      ) (builtins.readDir dir));

    pluginFiles = lib.listToAttrs (
      pluginEntries ./plugins/nightwatch75/dns-switcher "nightwatch75/dns-switcher"
      ++ pluginEntries ./plugins/rylos/syncthing "rylos/syncthing"
      ++ pluginEntries ./plugins/andrewdems/vpn-manager "andrewdems/vpn-manager"
      ++ pluginEntries ./plugins/davemhammer/tailscale "davemhammer/tailscale"
    );
  in {
    # Named `noctalia-shell` for compatibility with Niri's spawn-at-startup.
    packages.noctalia-shell = inputs.wrapper-modules.wrappers.noctalia.wrap {
      inherit pkgs;

      # Noctalia v5.0.1 from nixpkgs 26.05.
      package = pkgs.noctalia;

      env = {
        NOCTALIA_CACHE_DIR = "/home/raksodiano/.cache/noctalia/";
      };

      constructFiles = pluginFiles;

      settings = {
        shell = {
          polkit_agent = true;
          telemetry_enabled = false;
          offline_mode = true;
          corner_radius_scale = 0.0;
          circular_avatar = false;

          launcher = {
            layout = "simple";
            width = 560;
            search_position = "top";
            default_view = "recent";
            categories = false;
            show_icons = true;
            compact = true;
            app_grid = false;
          };
        };

        weather = {
          enabled = false;
        };

        theme = {
          mode = "dark";
          shell_mode = "follow";
          source = "builtin";
          builtin = "Gruvbox";
        };

        bar.default = {
          position = "top";
          thickness = 36;
          background_opacity = 0.85;
          compositor_blur = true;
          shadow = false;
          margin_edge = 0;
          margin_ends = 0;
          concave_edge_corners = false;
          padding = 12;
          widget_spacing = 6;
          radius = 0;
          capsule_radius = 0.0;

          start = [
            "control-center"
            "workspaces"
            "active_window"
          ];
          center = [
            "clock"
          ];
          end = [
            "media"
            "notifications"
            "group:sysmon"
            "tray"
            "volume"
            "rylos/syncthing:bar"
            "nightwatch75/dns-switcher:dns-switcher"
            "andrewdems/vpn-manager:bar"
            "davemhammer/tailscale:status"
            "network"
            "battery"
          ];

          capsule_group = [
            {
              border = "";
              id = "sysmon";
              members = [
                "sysmon_cpu"
                "sysmon_temp"
                "sysmon_ram"
              ];
              opacity = 1.0;
              padding = 6.0;
              radius = 0.0;
            }
          ];
        };

        widget = {
          clock = {
            anchor = true;
            color = "secondary";
            format = "{:%H:%M  %a %b %d}";
          };

          workspaces = {
            active_pill_size = 2.5;
            capsule = true;
            hide_when_empty = false;
            inactive_pill_size = 1.0;
            pill_scale = 0.80;
            show_labels = false;
          };

          active_window = {
            color = "secondary";
            display = "icon_and_text";
            icon_size = 14;
            max_length = 220;
            min_length = 80;
            title_scroll = "on_hover";
          };

          control-center = {
            color = "secondary";
            glyph = "menu-2";
          };

          media = {
            hide_when_no_media = true;
            title_scroll = "on_hover";
            art_size = 14;
            min_length = 60;
            max_length = 140;
          };

          notifications = {
            color = "secondary";
          };

          sysmon_cpu = {
            type = "sysmon";
            stat = "cpu_usage";
            glyph = "cpu";
            show_value = true;
          };

          sysmon_temp = {
            type = "sysmon";
            stat = "cpu_temp";
            glyph = "temperature";
            show_value = false;
          };

          sysmon_ram = {
            type = "sysmon";
            stat = "ram_used";
            glyph = "device-sd-card";
            show_value = true;
          };

          tray = {
            capsule = true;
          };

          volume = {
            color = "secondary";
          };

          network = {
            color = "secondary";
            show_label = false;
          };

          battery = {
            color = "secondary";
          };

          "nightwatch75/dns-switcher:dns-switcher" = {
            show_label = true;
          };

          "rylos/syncthing:bar" = {
            show_pending = true;
          };

          "andrewdems/vpn-manager:bar" = {};

          "davemhammer/tailscale:status" = {
            show_counts = true;
            hide_when_healthy = false;
            flag_problem = true;
          };
        };

        # The wallpaper is set by swaybg from the Niri wrapper; Noctalia
        # does not paint one, and does not fetch a location for weather.
        wallpaper = {
          enabled = false;
        };

        plugins = {
          enabled = [
            "nightwatch75/dns-switcher"
            "rylos/syncthing"
            "andrewdems/vpn-manager"
            "davemhammer/tailscale"
          ];
          auto_update = "none";
        };
      };
    };
  };
}
