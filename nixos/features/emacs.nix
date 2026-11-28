# Emacs package set, daemon, Elisp symlink.
# Elisp config lives in ./emacs (out-of-store hjem link): edit it freely.
{ inputs, ... }:
let
  grammars = [
    "bash" "c" "cpp" "css" "dockerfile" "go" "html" "javascript"
    "json" "kdl" "markdown" "markdown-inline" "nix" "python"
    "rust" "toml" "tsx" "typescript" "vue" "yaml"
  ];

  # emacs-overlay supplies a daily MELPA/ELPA snapshot and newer Emacs builds.
  # Applied over the pinned nixpkgs so the rest of the system stays on 26.05.
  # The overlay's input is followed to nixpkgs (stable) for consistency; drop
  # `inputs.nixpkgs.follows = "nixpkgs"` in flake.nix to get cache hits from
  # nix-community.cachix.org (at the cost of an unstable base).
  mkPkgs = system:
    import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [ inputs.emacs-overlay.overlays.default ];
    };

  # Aggregate every init.d module into one file so
  # emacsWithPackagesFromUsePackage can resolve the :ensure declarations.
  mkEmacsConfig = pkgs:
    pkgs.runCommand "emacs-config-aggregate.el" {} ''
      ${pkgs.findutils}/bin/find ${../../emacs/init.d} -type f -name '*.el' -print0 \
        | ${pkgs.coreutils}/bin/sort -z \
        | ${pkgs.findutils}/bin/xargs -0 ${pkgs.coreutils}/bin/cat \
        | ${pkgs.coreutils}/bin/tr -d '\f\r' > $out
    '';

  mkEmacs = system:
    let
      pkgs = mkPkgs system;
      emacsConfig = mkEmacsConfig pkgs;
    in pkgs.emacsWithPackagesFromUsePackage {
      config = emacsConfig;
      alwaysEnsure = true;
      # 30.2 stable by default; switch to pkgs.emacs-unstable-pgtk for 31.1.90.
      package = pkgs.emacs-pgtk;
      extraEmacsPackages = epkgs: [
        epkgs.vterm
        epkgs.pdf-tools
        (epkgs.treesit-grammars.with-grammars
          (t: map (n: t."tree-sitter-${n}") grammars))
      ];
    };
in {
  perSystem = { system, ... }: {
    packages.emacs = mkEmacs system;
  };

  flake.nixosModules.emacs = {
    config,
    pkgs,
    lib,
    ...
  }: let
    user = config.preferences.user.name;
    emacs = mkEmacs pkgs.stdenv.hostPlatform.system;
  in {
    nixpkgs.overlays = [ inputs.emacs-overlay.overlays.default ];

    # Emacs 30.2 (cached) + every app the config calls.
    environment.systemPackages = [
      emacs
      pkgs.ripgrep
      pkgs.fd
      pkgs.delta
      pkgs.emacs-lsp-booster
      pkgs.tree-sitter
      pkgs.unzip
      pkgs.mpv
      # Use nodejs: deno/rusty-v8 is broken on the current nixpkgs pin.
      (pkgs.yt-dlp.override { jsRuntime = pkgs.nodejs; })
      pkgs.hunspell
      pkgs.hunspellDicts.en_US
      pkgs.hunspellDicts.es_ES
      pkgs.enchant
      pkgs.cmake
      pkgs.gcc
      pkgs.pkg-config
      pkgs.poppler_gi
      pkgs.cairo
      pkgs.python3
      pkgs.nodejs
      pkgs.cargo
      pkgs.go
      pkgs.clang-tools

      # Emacs integrations: secrets, export, formatting, LSP servers.
      pkgs.gnupg
      pkgs.pandoc
      pkgs.black
      pkgs.prettier
      pkgs.python3Packages.python-lsp-server
      pkgs.typescript
      pkgs.typescript-language-server
      pkgs.bash-language-server
      pkgs.rust-analyzer
      pkgs.gopls
      pkgs.marksman
      pkgs.yaml-language-server
      pkgs.vscode-langservers-extracted
      pkgs.nil
      pkgs.nixd
      pkgs.direnv

      # DAP adapters for dape.
      pkgs.python3Packages.debugpy
      pkgs.delve
      pkgs.lldb
      pkgs.vscode-js-debug
      pkgs.vscode-extensions.xdebug.php-debug
      (pkgs.php.withExtensions (_: [ pkgs.php.extensions.xdebug ]))
    ];

    # gpg-agent for pass and the .gpg files of ~/.secrets (EPA).
    programs.gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-gnome3;
    };

    hjem.users.${user} = {
      # Out-of-store link to the repo checkout.
      files.".config/emacs".source = "/home/${user}/.config-nixos/emacs";

      # starts before niri and with a minimal PATH; set both.
      systemd.services.emacs = {
        description = "Emacs daemon";
        wantedBy = [ "default.target" ];
        environment = {
          # Absolute PATH: systemd Environment= does not expand $HOME/$USER.
          # Include common user bins so CLI agents are discoverable by Emacs.
          PATH = lib.mkForce (lib.concatStringsSep ":" (
            map (profile: "${profile}/bin") config.environment.profiles
            ++ [
              "/run/wrappers/bin"
              "/home/${user}/.nix-profile/bin"
              "/home/${user}/.local/state/nix/profile/bin"
              "/home/${user}/.local/bin"
              "/home/${user}/.cargo/bin"
              "/home/${user}/.npm-global/bin"
              "/home/${user}/.bun/bin"
              "/home/${user}/.local/share/pnpm"
              "/home/${user}/.opencode/bin"
              "/home/${user}/go/bin"
            ]
          ));
          WAYLAND_DISPLAY = "wayland-1";
          XDG_CURRENT_DESKTOP = "niri";
          XDG_SESSION_TYPE = "wayland";
          # Disable runtime :ensure installs; deps come from the Nix closure.
          MY_NIX_EMACS = "1";
        };
        serviceConfig = {
          Type = "simple";
          ExecStart = "${emacs}/bin/emacs --fg-daemon";
          ExecStop = "-${emacs}/bin/emacsclient --eval '(kill-emacs)'";
          TimeoutStopSec = 10;
          Restart = "on-failure";
          RestartSec = 2;
        };
      };
    };
  };
}
