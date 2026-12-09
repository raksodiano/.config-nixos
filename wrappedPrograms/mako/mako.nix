{...}: {
  perSystem = {pkgs, ...}: let
    config = ./config;
  in {
    packages.mako = pkgs.symlinkJoin {
      name = "mako-wrapped";
      paths = [pkgs.mako];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/mako \
          --add-flags "--config ${config}"
      '';
      meta.mainProgram = "mako";
    };
  };
}
