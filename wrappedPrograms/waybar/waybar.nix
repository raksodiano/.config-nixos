{...}: {
  perSystem = {pkgs, ...}: let
    configJson = "/home/raksodiano/.config-nixos/wrappedPrograms/waybar/config.jsonc";
    styleCss = "/home/raksodiano/.config-nixos/wrappedPrograms/waybar/style.css";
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
