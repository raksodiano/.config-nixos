{
  description = "Personal NixOS 26.05 configuration for labyrinth (ThinkPad T480)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    # Stable channel for packages where binaries are preferred over local builds.
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";

    # Brave from nixos-unstable, independent of the pinned branch.
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # Framework used to structure the flake. Every .nix file is imported
    # automatically by the custom function at the bottom of this file.
    flake-parts.url = "github:hercules-ci/flake-parts";

    # Kept in the flake for a future migration to a btrfs/impermanence setup.
    # They are not imported by the active host yet.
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

    # Daily MELPA/ELPA snapshot + newer Emacs builds, applied as an overlay
    # over the pinned nixpkgs (see nixos/features/emacs.nix).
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

  # Import all .nix files from the current directory except flake.nix and
  # files prefixed with "_", recursively.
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
