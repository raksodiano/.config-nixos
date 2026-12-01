{
  flake.nixosModules.tmux = {pkgs, ...}: {
    programs.tmux = {
      enable = true;

      terminal = "tmux-256color";
      keyMode = "vi";
      baseIndex = 1;
      escapeTime = 0;
      historyLimit = 50000;

      plugins = [];

      extraConfig = ''
        # Extended keys (Shift/Ctrl+Enter)
        set -g extended-keys on

        # Pin plugin install path
        set -g @tpm_plugins_path "$HOME/.tmux/plugins"

        # Let TPM see the path
        set-environment -g TMUX_PLUGIN_MANAGER_PATH "$HOME/.tmux/plugins"

        # set -g prefix C-b
        unbind C-Space
        set -g prefix C-Space
        bind C-Space send-prefix

        # Reload config file
        bind r source-file ~/.config/tmux/tmux.conf \; display-message "tmux.conf reloaded"

        # At top
        set-option -g status-position top

        # Movement
        bind-key -n C-Left select-pane -L
        bind-key -n C-Down select-pane -D
        bind-key -n C-Right select-pane -R
        bind-key -n C-Up select-pane -U

        # Move between panes with vim keys (Alt+hjkl)
        bind -n M-h select-pane -L
        bind -n M-j select-pane -D
        bind -n M-k select-pane -U
        bind -n M-l select-pane -R

        # Move between windows with vim keys (prefix+H/L)
        bind -r H select-window -t -1
        bind -r L select-window -t +1

        # move with vim keys in pane selection
        set-window-option -g mode-keys vi   # vi style key bindings
        bind-key v copy-mode
        bind-key -T copy-mode-vi v send-keys -X begin-selection
        bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
        bind-key -T copy-mode-vi y send-keys -X copy-selection-and-cancel

        # Fine adjustment (1 or 2 cursor cells per bump)
        bind -n S-Left resize-pane -L 2
        bind -n S-Right resize-pane -R 2
        bind -n S-Down resize-pane -D 1
        bind -n S-Up resize-pane -U 1

        # Splitting windows
        bind-key - split-window -v -c '#{pane_current_path}'
        bind-key \\ split-window -h -c '#{pane_current_path}'

        # New window
        bind c new-window -c "#{pane_current_path}"

        # Break window
        bind-key b break-pane -d

        # bind-key d split-window -h 'gotop'
        bind-key t split-window -h -c 'nvim ~/Vaults/inbox.md'

        # Start windows and panes at 1, not 0
        set -g base-index 1
        setw -g pane-base-index 1

        # THEME
        set -g default-terminal "tmux-256color"
        set -ag terminal-overrides ",xterm-256color:RGB"

        #List of plugins------------------------#
        set -g @plugin 'tmux-plugins/tpm'
        set -g @plugin 'tmux-plugins/tmux-sensible'
        # resurrect/continuum disabled: no auto save/restore layouts
        set -g @plugin 'omerxx/tmux-sessionx'
        set -g @plugin 'jimeh/tmuxifier'
        ## Manual gruvbox status (no powerline separators)
        set -g status-style "bg=#3c3836,fg=#ebdbb2"
        set -g status-left "#[bg=#98971a,fg=#282828,bold] #S #[bg=#3c3836,fg=#98971a]"
        set -g status-right "#[fg=#98971a] %H:%M "
        set -g window-status-format " #I:#W "
        set -g window-status-current-format "#[bg=#98971a,fg=#282828,bold] #I:#W "

        # Scrolling
        set -g @plugin 'noscript/tmux-mighty-scroll'
        set -g mouse on
        set -g @mighty-scroll-interval 3
        set -g @mighty-scroll-by-line 'man fzf'
        set -g @mighty-scroll-select-pane off

        # Tmux Yank
        set -g @plugin 'tmux-plugins/tmux-yank'

        run '~/.tmux/plugins/tpm/tpm'
      '';
    };
  };
}
