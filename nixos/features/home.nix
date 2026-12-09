{
  flake.nixosModules.home = {
    config,
    pkgs,
    ...
  }: let
    user = config.preferences.user.name;
  in {
    hjem.users.${user} = {
      xdg.config.files."starship.toml" = {
        text = builtins.readFile ./starship.toml;
      };

      xdg.config.files."opencode/cli.json" = {
        text = builtins.toJSON {
          "$schema" = "https://opencode.ai/v2/cli.json";
          theme = {
            name = "gruvbox";
            mode = "system";
          };
        };
      };

      # Provider definitions only. API keys are referenced with OpenCode's
      # {file:...} substitution and live outside the repo, in ~/.secrets/.
      xdg.config.files."opencode/opencode.jsonc" = {
        source = ./opencode.json;
      };

      # Crush config: reads credentials from ~/.secrets at runtime.
      xdg.config.files."crush/crushrc" = {
        text = ''
          provider add litellm \
            --name "LiteLLM (local secrets)" \
            --type completions \
            --base-url "$(cat "$HOME/.secrets/opencode-litellm.baseurl" 2>/dev/null)/" \
            --api-key "$(cat "$HOME/.secrets/opencode-litellm.key" 2>/dev/null)"

          model add litellm/deepseek/deepseek-coder \
            --name "DeepSeek Coder (LiteLLM)" \
            --context-window 128000 \
            --default-max-tokens 8192
        '';
      };

      # Keep SSH config out of Nix; manage ~/.ssh/config manually.

      xdg.config.files."mimeapps.list" = {
        # Firefox keeps its http handlers; images go to imv instead of
        # whatever happens to be first in the system mimeinfo.cache.
        text = ''
          [Default Applications]
          x-scheme-handler/http=firefox.desktop
          x-scheme-handler/https=firefox.desktop
          x-scheme-handler/chrome=firefox.desktop
          text/html=firefox.desktop
          application/x-extension-htm=firefox.desktop
          application/x-extension-html=firefox.desktop
          application/x-extension-shtml=firefox.desktop
          application/xhtml+xml=firefox.desktop
          application/x-extension-xhtml=firefox.desktop
          application/x-extension-xht=firefox.desktop
          image/x-farbfeld=imv.desktop
          image/tiff=imv.desktop
          image/png=imv.desktop
          image/x-png=imv.desktop
          image/jpeg=imv.desktop
          image/jpg=imv.desktop
          image/pjpeg=imv.desktop
          image/svg+xml=imv.desktop
          image/gif=imv.desktop
          image/bmp=imv.desktop
          image/x-bmp=imv.desktop
          image/heif=imv.desktop
          image/avif=imv.desktop
          image/jxl=imv.desktop
          image/webp=imv.desktop
          image/qoi=imv.desktop

          [Added Associations]
          x-scheme-handler/http=firefox.desktop;
          x-scheme-handler/https=firefox.desktop;
          x-scheme-handler/chrome=firefox.desktop;
          text/html=firefox.desktop;
          application/x-extension-htm=firefox.desktop;
          application/x-extension-html=firefox.desktop;
          application/x-extension-shtml=firefox.desktop;
          application/xhtml+xml=firefox.desktop;
          application/x-extension-xhtml=firefox.desktop;
          application/x-extension-xht=firefox.desktop;
          image/x-farbfeld=imv.desktop;
          image/tiff=imv.desktop;
          image/png=imv.desktop;
          image/x-png=imv.desktop;
          image/jpeg=imv.desktop;
          image/jpg=imv.desktop;
          image/pjpeg=imv.desktop;
          image/svg+xml=imv.desktop;
          image/gif=imv.desktop;
          image/bmp=imv.desktop;
          image/x-bmp=imv.desktop;
          image/heif=imv.desktop;
          image/avif=imv.desktop;
          image/jxl=imv.desktop;
          image/webp=imv.desktop;
          image/qoi=imv.desktop;
        '';
      };

      xdg.config.files."xfce4/xfconf/xfce-perchannel-xml/xsettings.xml".text = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <channel name="xsettings" version="1.0">
          <property name="Net" type="empty">
            <property name="ThemeName" type="string" value="Adwaita-dark"/>
            <property name="IconThemeName" type="string" value="Papirus-Dark"/>
          </property>
        </channel>
      '';

      files.".tmux/plugins/tpm" = {
        source = pkgs.fetchFromGitHub {
          owner = "tmux-plugins";
          repo = "tpm";
          rev = "e261deb1b47614eed3400089ce7197dc68acc4eb";
          sha256 = "sha256-oRKUZNyJYQXlkeQfbEYiltUEBpvdwn2SoEBWHVUNmrA=";
        };
      };
    };
  };
}
