{lib, ...}: {
  perSystem = {pkgs, ...}: let
    configJson = ./config.jsonc;
    styleCss = ./style.css;
  in {
    packages.waybar = pkgs.symlinkJoin {
      name = "waybar-wrapped";
      paths = [pkgs.waybar];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/waybar \
          --add-flags "--config ${configJson} --style ${styleCss}"
      '';
      meta.mainProgram = "waybar";
    };
  };
}
