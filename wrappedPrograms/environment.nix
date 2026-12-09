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
    # Default terminal.
    packages.terminal = self'.packages.alacritty;

    # Main login shell with bundled CLI tools.
    packages.environment = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = self'.packages.zsh;
      runtimeInputs = [
        # Nix.
        pkgs.nil
        pkgs.nixd
        pkgs.statix
        pkgs.alejandra
        pkgs.manix
        pkgs.nix-inspect
        pkgs.nh

        # Core CLI.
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

        # Search/navigation.
        pkgs.fzf
        pkgs.zoxide
        pkgs.bash-completion
        pkgs.starship
        pkgs.dust
        pkgs.eza
        pkgs.bat
        pkgs.zathura
        pkgs.fastfetch

        # System tools.
        pkgs.htop
        pkgs.btop
        pkgs.imagemagick
        pkgs.imv
        pkgs.ffmpeg

        # Git/media.
        pkgs.lazygit
        pkgs.mpc

        # AI agents (read secrets at runtime).
        self'.packages.crush
        self'.packages.aider-chat
        self'.packages.goose-cli
        self'.packages.pi-coding-agent

        # Wrapped tools.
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
