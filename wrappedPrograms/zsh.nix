{
  inputs,
  lib,
  ...
}: {
  perSystem = {pkgs, ...}: let
    zshrc =
      pkgs.writeText "zshrc"
      ''
        # Zsh config.

        # Completions.
        fpath=(${pkgs.zsh-completions}/share/zsh/site-functions $fpath)
        autoload -Uz compinit && compinit

        # Plugins.
        source ${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
        source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

        # Prompt.
        eval "$(${lib.getExe pkgs.starship} init zsh)"
        # History.
        HISTFILE="$HOME/.zsh_history"
        HISTSIZE=10000
        SAVEHIST=10000
        setopt INC_APPEND_HISTORY
        setopt SHARE_HISTORY
        setopt HIST_IGNORE_DUPS
        setopt HIST_IGNORE_SPACE

        # fzf.
        source ${pkgs.fzf}/share/fzf/completion.zsh
        source ${pkgs.fzf}/share/fzf/key-bindings.zsh

        export EDITOR=emacs
        export VISUAL=emacs

        # Volta.
        export VOLTA_HOME="$HOME/.volta"
        export PATH="$VOLTA_HOME/bin:$PATH:$HOME/bin"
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
