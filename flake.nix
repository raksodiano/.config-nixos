{
  description = "Personal NixOS 26.05 configuration for labyrinth (ThinkPad T480)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    # Stable nixpkgs channel.
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";

    # Brave from nixpkgs unstable.
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # Flake framework.
    # All .nix files are imported automatically below.
    flake-parts.url = "github:hercules-ci/flake-parts";

    # Kept for a future btrfs/impermanence setup.
    # Not used by the current host.
    impermanence.url = "github:nix-community/impermanence";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wrappers.url = "github:Lassulus/wrappers";
    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";

    # Emacs overlay for newer Emacs and MELPA/ELPA packages.
    # See nixos/features/emacs.nix.
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Import all .nix files except flake.nix and
  # files starting with "_".
  outputs = inputs: let
    inherit (inputs.nixpkgs) lib;
    inherit (lib.fileset) toList fileFilter;

    isNixModule = file:
      file.hasExt "nix"
      && file.name != "flake.nix"
      && !lib.hasPrefix "_" file.name;

    importTree = path:
      toList (fileFilter isNixModule path);

    mkFlake = inputs.flake-parts.lib.mkFlake {inherit inputs;};
  in
    mkFlake {imports = importTree ./.;};
}
