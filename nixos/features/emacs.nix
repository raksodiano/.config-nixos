# Emacs package and daemon config.
# Elisp config is linked from ./emacs.
{inputs, ...}: let
  grammars = [
    "bash"
    "c"
    "cpp"
    "css"
    "dockerfile"
    "go"
    "html"
    "javascript"
    "json"
    "kdl"
    "markdown"
    "markdown-inline"
    "nix"
    "python"
    "rust"
    "toml"
    "tsx"
    "typescript"
    "vue"
    "yaml"
  ];

  # Emacs overlay over pinned nixpkgs.
  mkPkgs = system:
    import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [
        inputs.emacs-overlay.overlays.default
        (final: prev: {
          emacsPackagesFor = emacs:
            (prev.emacsPackagesFor emacs).overrideScope (efinal: eprev: {
              # Build jabber's native OMEMO module so it is Nix-managed and GC-safe.
              jabber = eprev.jabber.overrideAttrs (old: {
                nativeBuildInputs = (old.nativeBuildInputs or []) ++ [final.pkg-config];
                buildInputs = (old.buildInputs or []) ++ [final.mbedtls];
                postBuild =
                  (old.postBuild or "")
                  + ''
                    if [ -d src ]; then
                      make -C src
                    fi
                  '';
                postInstall =
                  (old.postInstall or "")
                  + ''
                    module=src/jabber-omemo-core.so
                    if [ -f "$module" ]; then
                      lispdir="$(find "$out/share/emacs/site-lisp" -type f -name 'jabber-omemo.el' -printf '%h\n' -quit)"
                      if [ -n "$lispdir" ]; then
                        install -m755 "$module" "$lispdir/"
                      fi
                    fi
                  '';
              });
            });
        })
      ];
    };

  # Combine init.d modules for package resolution.
  mkEmacsConfig = pkgs:
    pkgs.runCommand "emacs-config-aggregate.el" {} ''
      ${pkgs.findutils}/bin/find ${../../emacs/init.d} -type f -name '*.el' -print0 \
        | ${pkgs.coreutils}/bin/sort -z \
        | ${pkgs.findutils}/bin/xargs -0 ${pkgs.coreutils}/bin/cat \
        | ${pkgs.coreutils}/bin/tr -d '\f\r' > $out
    '';

  mkEmacs = system: let
    pkgs = mkPkgs system;
    emacsConfig = mkEmacsConfig pkgs;
  in
    pkgs.emacsWithPackagesFromUsePackage {
      config = emacsConfig;
      alwaysEnsure = true;
      package = pkgs.emacs-pgtk;
      extraEmacsPackages = epkgs: [
        epkgs.jabber
        epkgs.vterm
        epkgs.pdf-tools
        (epkgs.treesit-grammars.with-grammars
          (t: map (n: t."tree-sitter-${n}") grammars))
      ];
    };
in {
  perSystem = {system, ...}: {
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
    # Emacs and related tools.
    environment.systemPackages = [
      emacs
      pkgs.ripgrep
      pkgs.fd
      pkgs.delta
      pkgs.emacs-lsp-booster
      pkgs.tree-sitter
      pkgs.unzip
      pkgs.yt-dlp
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

      # Emacs integrations and language servers.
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
      pkgs.direnv

      # DAP adapters.
      pkgs.python3Packages.debugpy
      pkgs.delve
      pkgs.lldb
      pkgs.vscode-js-debug
      pkgs.vscode-extensions.xdebug.php-debug
      (pkgs.php.withExtensions (_: [pkgs.php.extensions.xdebug]))
    ];

    # gpg-agent for pass and encrypted secrets.
    programs.gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-gnome3;
    };

    hjem.users.${user} = {
      # Link Emacs config from this repo.
      files.".config/emacs".source = "/home/${user}/.config-nixos/emacs";

      # Start Emacs daemon with explicit PATH.
      systemd.services.emacs = {
        description = "Emacs daemon";
        after = ["graphical-session.target"];
        partOf = ["graphical-session.target"];
        wantedBy = ["graphical-session.target"];
        environment = {
          # Use absolute PATH (systemd does not expand $HOME/$USER).
          # Include user bin paths for CLI tools.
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
          XDG_CURRENT_DESKTOP = "GNOME";
          XDG_SESSION_TYPE = "wayland";
          # Disable runtime package installs; Nix provides deps.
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
