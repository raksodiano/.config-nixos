{
  flake.nixosModules.appimage = {
    # Run AppImage binaries directly via binfmt registration.
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
  };
}
