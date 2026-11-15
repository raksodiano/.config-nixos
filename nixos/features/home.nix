{ flake.nixosModules.home = { config, pkgs, ... }: let
  user = config.preferences.user.name;
in {
  hjem.users.${user} = {
    xdg.config.files."starship.toml" = {
      text = builtins.readFile ./starship.toml;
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
}; }