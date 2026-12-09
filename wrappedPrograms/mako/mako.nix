{...}: {
  perSystem = {pkgs, ...}: let
    config = ./config;
  in {
    # Provide a wrapped `mako` and also a `makoctl`-compatible package name in PATH via mako.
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
