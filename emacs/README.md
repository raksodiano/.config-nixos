# emacs

Minimal Emacs configuration, managed by Nix (`~/.config/emacs` is a hjem
symlink into this directory).

## Packages

Packages come from ELPA/MELPA via `use-package` + `:ensure t` and install
themselves on first launch.

## Layout

- `early-init.el` — chrome, package setup, GC tuning.
- `init.el` — entry point, loads `init.d/`.
- `init.d/defaults.el` — safe defaults.
- `init.d/ui.el` — gruvbox theme.
- `init.d/completion.el` — vertico + orderless + marginalia + consult.
- `init.d/org.el` — org basics and capture template.
- `init.d/magit.el` — Magit on `C-c g`.
