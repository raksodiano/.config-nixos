{
  inputs,
  lib,
  ...
}: {
  perSystem = {pkgs, ...}: let
    zshrc =
      pkgs.writeText "zshrc"
      ''
        # Interactive shell configuration for zsh.

        # Completion system.
        fpath=(${pkgs.zsh-completions}/share/zsh/site-functions $fpath)
        autoload -Uz compinit && compinit

        # Plugins.
        source ${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
        source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

        # Prompt and navigation.
        eval "$(${lib.getExe pkgs.starship} init zsh)"
        eval "$(${lib.getExe pkgs.zoxide} init zsh)"

        # History.
        HISTFILE="$HOME/.zsh_history"
        HISTSIZE=10000
        SAVEHIST=10000
        setopt INC_APPEND_HISTORY
        setopt SHARE_HISTORY
        setopt HIST_IGNORE_DUPS
        setopt HIST_IGNORE_SPACE

        # fzf integration.
        source ${pkgs.fzf}/share/fzf/completion.zsh
        source ${pkgs.fzf}/share/fzf/key-bindings.zsh

        function lf {
            cd "$(command lf -print-last-dir "$@")"
        }

        export EDITOR=emacs
        export VISUAL=emacs

        export PATH="$PATH:$HOME/bin"
      '';

    zshConfDir = pkgs.runCommand "zsh-conf" {} ''
      mkdir -p $out
      cp ${zshrc} $out/.zshrc
    '';
  in {
    packages.zsh = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.zsh;
      env = {
        ZDOTDIR = "${zshConfDir}";
      };
    };
  };
}
