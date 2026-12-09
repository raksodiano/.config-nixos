{inputs, ...}: {
  flake.nixosModules.nix = {
    pkgs,
    config,
    ...
  }: {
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
      # Prefer downloading prebuilt binaries from caches when available.
      always-allow-substitutes = true;
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];

      # Keep enough free space so builds don't push the system into OOM/disk-full.
      min-free = 1 * 1024 * 1024 * 1024; # 1 GiB
      max-free = 5 * 1024 * 1024 * 1024; # 5 GiB
    };

    # Limit nix-daemon resource usage to reduce system-wide collapse during builds.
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

    # Run unpatched dynamic binaries (e.g. npm global/native addons).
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

    # Work around deno/rusty-v8 build failure on the current nixpkgs pin.
    # emacs-overlay supplies Emacs builds and a daily MELPA/ELPA snapshot.
    nixpkgs.overlays = [
      (_final: prev: {
        yt-dlp = prev.yt-dlp.override {jsRuntime = prev.nodejs;};
      })
      inputs.emacs-overlay.overlays.default
    ];

    environment.systemPackages = with pkgs; [
      # Nix tooling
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
