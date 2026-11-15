{self, ...}: {
  flake.nixosModules.general = {
    pkgs,
    config,
    ...
  }: {
    imports = [
      self.nixosModules.extra_hjem
      self.nixosModules.gtk
      self.nixosModules.nix
      self.nixosModules.home
    ];

    users.users.${config.preferences.user.name} = {
      isNormalUser = true;
      description = "raksodiano";
      extraGroups = [
        "wheel"
        "networkmanager"
        "video"
        "render"
        "input"
        "audio"
        "docker"
      ];
      shell = self.packages.${pkgs.stdenv.hostPlatform.system}.environment;
    };

    # The wrapped shell is not part of the default shell list, and login
    # programs (chsh, getty) refuse to start shells that are not in here.
    environment.shells = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.environment
    ];

    users.mutableUsers = true;

    security.sudo.wheelNeedsPassword = true;

    environment.systemPackages = with pkgs; [
      git
    ];
  };
}
