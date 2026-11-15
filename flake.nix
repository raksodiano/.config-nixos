{
  description = "Personal NixOS 26.05 configuration for labyrinth (ThinkPad T480)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    # Brave from nixos-unstable, independent of the pinned branch.
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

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

    hjem = {
      url = "github:feel-co/hjem";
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
