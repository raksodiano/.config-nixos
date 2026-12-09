{
  lib,
  inputs,
  self,
  ...
}: {
  perSystem = {
    pkgs,
    self',
    ...
  }: {
    # Terminal used by the desktop and by the rest of the environment.
    packages.terminal = self'.packages.alacritty;

    # Primary login shell. Everything listed in runtimeInputs is available
    # inside the shell without polluting the system profile.
    packages.environment = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = self'.packages.zsh;
      runtimeInputs = [
        # nix
        pkgs.nil
        pkgs.nixd
        pkgs.statix
        pkgs.alejandra
        pkgs.manix
        pkgs.nix-inspect
        pkgs.nh

        # core cli
        pkgs.brush
        pkgs.file
        pkgs.zip
        pkgs.p7zip
        pkgs.wget
        pkgs.curl
        pkgs.psmisc
        pkgs.less
        pkgs.rsync
        pkgs.openssh
        pkgs.jq
        pkgs.yq-go
        pkgs.tree

        # search / navigation
        pkgs.fzf
        pkgs.zoxide
        pkgs.bash-completion
        pkgs.starship
        pkgs.dust
        pkgs.eza
        pkgs.bat
        pkgs.zathura
        pkgs.fastfetch

        # system
        pkgs.htop
        pkgs.btop
        pkgs.imagemagick
        pkgs.imv
        pkgs.ffmpeg

        # git / media
        pkgs.lazygit
        pkgs.mpc
        pkgs.rmpc

        # ai coding agents (wrapped to read credentials from ~/.secrets at runtime)
        self'.packages.crush
        self'.packages.aider-chat
        self'.packages.goose-cli
        self'.packages.pi-coding-agent

        # wrapped
        self'.packages.lf
        self'.packages.git
      ];
      env = {
        EDITOR = "emacs";
        VISUAL = "emacs";
        PAGER = "less -R";
        NH_FLAKE = "/home/raksodiano/.config-nixos";
        BAT_THEME = "gruvbox-dark";
      };
    };
  };
}
