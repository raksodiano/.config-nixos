# Emacs package set, daemon, Elisp symlink.
# Elisp config lives in ./emacs (out-of-store hjem link): edit it freely.
{ inputs, ... }:
let
  mkEmacs = system:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      # Tree-sitter grammars from Nix: no runtime cloning or C builds.
      grammars = [
        "bash" "c" "cpp" "css" "dockerfile" "go" "html" "javascript"
        "json" "kdl" "markdown" "markdown-inline" "nix" "python"
        "rust" "toml" "tsx" "typescript" "vue" "yaml"
      ];
      # 30.2 is the latest Emacs in cache.nixos.org (26.05).
    in pkgs.emacs30-pgtk.pkgs.emacsWithPackages (ps: [
      ps.vterm
      ps.pdf-tools
      (ps.treesit-grammars.with-grammars
        (t: map (n: t."tree-sitter-${n}") grammars))
    ]);
in {
  perSystem = { pkgs, ... }: {
    packages.emacs = mkEmacs pkgs.stdenv.hostPlatform.system;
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
    # Emacs 30.2 (cached) + every app the config calls.
    environment.systemPackages = [
      emacs
      pkgs.ripgrep
      pkgs.fd
      pkgs.delta
      pkgs.tree-sitter
      pkgs.unzip
      pkgs.mpv
      pkgs.yt-dlp
      pkgs.hunspell
      pkgs.hunspellDicts.en_US
      pkgs.hunspellDicts.es_ES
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
    ];

    # gpg-agent for pass and the .gpg files of ~/.secrets (EPA).
    programs.gnupg.agent.enable = true;

    hjem.users.${user} = {
      # Out-of-store link to the repo checkout.
      files.".config/emacs".source = "/home/${user}/.config-nixos/emacs";

      # starts before niri and with a minimal PATH; set both.
      systemd.services.emacs = {
        description = "Emacs daemon";
        wantedBy = [ "default.target" ];
        environment = {
          # Same PATH as the system profile.
          PATH = lib.mkForce (lib.concatStringsSep ":" (
            map (profile: "${profile}/bin") config.environment.profiles
            ++ [ "/run/wrappers/bin" ]
          ));
          WAYLAND_DISPLAY = "wayland-1";
          XDG_CURRENT_DESKTOP = "niri";
          XDG_SESSION_TYPE = "wayland";
        };
        serviceConfig = {
          Type = "simple";
          ExecStart = "${emacs}/bin/emacs --fg-daemon";
          Restart = "on-failure";
          RestartSec = 2;
        };
      };
    };
  };
}
