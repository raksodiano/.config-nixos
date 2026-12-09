{self, ...}: {
  flake.nixosModules.vscodium = {
    pkgs,
    ...
  }: {
    environment.systemPackages = [
      pkgs.vscodium
    ];

    # Wayland support.
    environment.sessionVariables = {
      OZONE_PLATFORM_HINT = "auto";
    };
  };
}
