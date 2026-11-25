{
  inputs,
  lib,
  ...
}: {
  perSystem = {pkgs, ...}: let
    brushConf =
      pkgs.writeText "brushrc"
      # bash
      ''
        # Interactive shell configuration for brush.
        eval "$(${lib.getExe pkgs.starship} init bash)"
        eval "$(${lib.getExe pkgs.zoxide} init bash)"

        # Flush new history lines after every command so that closing the
        # terminal window (instead of typing `exit`) does not lose them.
        PROMPT_COMMAND="history -a''${PROMPT_COMMAND:+;$PROMPT_COMMAND}"

        # fzf's bash/readline integration scripts are not compatible with brush's
        # reedline backend (bind -x and readline hooks do not control reedline).
        # Skip them in brush to avoid broken completion/keybinding behavior.
        if [ -z "''${BRUSH_VERSION:-}" ]; then
          source ${pkgs.fzf}/share/fzf/completion.bash
          source ${pkgs.fzf}/share/fzf/key-bindings.bash
        fi

        if [ -f ${pkgs.bash-completion}/share/bash-completion/bash_completion ]; then
            source ${pkgs.bash-completion}/share/bash-completion/bash_completion
        fi

        alias ls='eza --icons --group-directories-first'
        alias ll='eza -lh --icons --group-directories-first'
        alias la='eza -lah --icons --group-directories-first'
        alias lt='eza --tree --level=2 --icons'
        alias cat='bat --paging=never'
        alias grep='rg'
        alias ff='fastfetch'
        alias vim='emacs -nw'
        alias vi='emacs -nw'

        function lf {
            cd "$(command lf -print-last-dir "$@")"
        }

        export EDITOR=emacs
        export VISUAL=emacs

        export PATH="$PATH:$HOME/bin"
      '';
  in {
    packages.brush = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.brush;
      flags = {
        "--rcfile" = "${brushConf}";
      };
    };
  };
}
