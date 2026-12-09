{
  flake.nixosModules.appimage = {
    # Run AppImage binaries.
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
  };
}
