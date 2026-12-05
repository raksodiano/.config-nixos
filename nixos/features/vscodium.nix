{self, ...}: {
  flake.nixosModules.vscodium = {
    pkgs,
    ...
  }: {
    environment.systemPackages = [
      pkgs.vscodium
    ];

    # Wayland support hint
    environment.sessionVariables = {
      OZONE_PLATFORM_HINT = "auto";
    };
  };
}
