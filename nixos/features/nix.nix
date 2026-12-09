{inputs, ...}: {
  flake.nixosModules.nix = {
    pkgs,
    config,
    ...
  }: let
    caches = builtins.fromJSON (builtins.readFile ../dotfiles/nix-caches.json);
  in {
    imports = [
      inputs.nix-index-database.nixosModules.nix-index
    ];

    programs.nix-index-database = {
      enable = true;
      comma.enable = true;
    };

    programs.direnv = {
      enable = true;
      silent = false;
      loadInNixShell = true;
      nix-direnv.enable = true;
    };

    nix.settings = {
      experimental-features = ["nix-command" "flakes"];
      trusted-users = ["root" config.preferences.user.name];
      warn-dirty = false;
      # Prefer binary caches.
      always-allow-substitutes = true;
      substituters = caches.substituters;
      trusted-public-keys = caches.trusted-public-keys;

      # Keep free disk space during builds.
      min-free = 1 * 1024 * 1024 * 1024; # 1 GiB
      max-free = 5 * 1024 * 1024 * 1024; # 5 GiB
    };

    # Limit nix-daemon resource use.
    systemd.services.nix-daemon.serviceConfig = {
      MemoryHigh = "70%";
      MemoryMax = "85%";
      MemorySwapMax = "50%";
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    nix.optimise = {
      automatic = false;
      dates = ["03:00"];
    };

    # Run unpatched dynamic binaries.
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        zlib
        fuse3
        icu
        nss
        nspr
        openssl
        curl
        expat
        glib
        util-linux
        libuuid
        libxml2
        libxslt
        libGL
        libdrm
        mesa
        fontconfig
        freetype
        dbus
        alsa-lib
        at-spi2-core
        cups
        libxkbcommon
        libxcb
        libx11
        libxcursor
        libxext
        libxi
        libxrandr
        libxrender
        libxtst
      ];
    };

    nixpkgs.config.allowUnfree = true;

    # Work around a deno/rusty-v8 build issue.
    # Emacs overlay for Emacs and package snapshots.
    nixpkgs.overlays = [
      (_final: prev: {
        yt-dlp = prev.yt-dlp.override {jsRuntime = prev.nodejs;};
      })
      inputs.emacs-overlay.overlays.default
    ];

    environment.systemPackages = with pkgs; [
      # Nix tools.
      nil
      nixd
      statix
      deadnix
      alejandra
      manix
      nix-inspect
      nix-tree
      nix-diff
      nh
      nix-output-monitor
      nurl
      nix-init
      nix-update
      nixpkgs-review
    ];
  };
}
