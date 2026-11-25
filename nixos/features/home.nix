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

      xdg.config.files."brush/config.toml" = {
        text = ''
          [ui]
          syntax-highlighting = true
        '';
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

      xdg.config.files."rmpc/config.ron" = {
        source = ./rmpc/config.ron;
      };

      xdg.config.files."rmpc/themes/gruvbox.ron" = {
        source = ./rmpc/themes/gruvbox.ron;
      };

      # SSH client configuration. The private key is intentionally not
      # managed here; generate it yourself with `ssh-keygen -t ed25519`.
      # AddKeysToAgent loads the key into the ssh-agent (programs.ssh.startAgent)
      # on first use so the passphrase is only typed once per session.
      files.".ssh/config" = {
        # `permissions` is only supported for non-symlink file types.
        type = "copy";
        text = ''
          Host *
              AddKeysToAgent yes
              IdentityFile ~/.ssh/id_ed25519

          Host github.com
              HostName github.com
              User git
        '';
        permissions = "600";
      };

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
