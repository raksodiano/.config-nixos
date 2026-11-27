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

    # Start a per-session ssh-agent for the user and export SSH_AUTH_SOCK.
    # Keys are loaded on first use via AddKeysToAgent in ~/.ssh/config.
    programs.ssh.startAgent = true;

    # programs.niri enables gnome-keyring by default, and gcr-ssh-agent
    # (its SSH agent component) conflicts with programs.ssh.startAgent.
    # Keep gnome-keyring for Secret Service / prompters, but use the
    # plain ssh-agent as the single SSH agent.
    services.gnome.gcr-ssh-agent.enable = false;

    users.mutableUsers = true;

    security.sudo.wheelNeedsPassword = true;

    systemd.user.services.bifrost = {
      description = "Bifrost local LLM gateway";
      # Disabled by default; start manually with:
      #   systemctl --user start bifrost
      wantedBy = [ ];
      serviceConfig = {
        ExecStart = "/home/raksodiano/.local/bin/bifrost-start";
        Restart = "on-failure";
        Environment = "PATH=/run/current-system/sw/bin:/usr/bin:/bin";
      };
    };

    environment.systemPackages = with pkgs; [
      git
      gnumake
      lazysql
      harlequin
      self.packages.${pkgs.stdenv.hostPlatform.system}.opencode
      self.packages.${pkgs.stdenv.hostPlatform.system}.freebuff
      self.packages.${pkgs.stdenv.hostPlatform.system}.bifrost
      self.packages.${pkgs.stdenv.hostPlatform.system}.qwen-code
      self.packages.${pkgs.stdenv.hostPlatform.system}.crush
      self.packages.${pkgs.stdenv.hostPlatform.system}.aider-chat
      self.packages.${pkgs.stdenv.hostPlatform.system}.goose-cli
      self.packages.${pkgs.stdenv.hostPlatform.system}.pi-coding-agent
    ];
  };
}
