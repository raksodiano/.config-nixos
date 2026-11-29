{inputs, ...}: {
  flake.nixosModules.nix = {pkgs, ...}: {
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
      trusted-users = ["root" "raksodiano"];
      warn-dirty = false;
      max-jobs = 7; # Keep 1 core free for interactive use.
      cores = 0;
      download-buffer-size = 268435456; # 256 MiB
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    nix.optimise = {
      automatic = false;
      dates = [ "03:00" ];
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
    nixpkgs.overlays = [
      (_final: prev: {
        yt-dlp = prev.yt-dlp.override { jsRuntime = prev.nodejs; };
      })
    ];

    environment.systemPackages = with pkgs; [
      # Nix tooling
      nil
      nixd
      statix
      alejandra
      manix
      nix-inspect
      nh
    ];
  };
}
