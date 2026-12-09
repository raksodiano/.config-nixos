{
  flake.nixosModules.tmux = {
    programs.tmux = {
      enable = true;

      terminal = "tmux-256color";
      keyMode = "vi";
      baseIndex = 1;
      escapeTime = 0;
      historyLimit = 50000;

      plugins = [];

      extraConfig = builtins.readFile ../dotfiles/tmux.conf;
    };
  };
}
