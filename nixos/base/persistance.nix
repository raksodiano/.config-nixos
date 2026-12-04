{
  flake.nixosModules.persistance = {lib, ...}: {
    # Placeholders for a future btrfs/impermanence migration; unused on ext4.
    options.persistance = {
      enable = lib.mkEnableOption "enable persistance";

      nukeRoot.enable = lib.mkEnableOption "Destroy /root on every boot";

      volumeGroup = lib.mkOption {
        type = lib.types.str;
        default = "btrfs_vg";
        description = "Btrfs volume group name.";
      };

      user = lib.mkOption {
        type = lib.types.str;
        default = "raksodiano";
        description = "Main user.";
      };

      directories = lib.mkOption {
        type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
        default = [];
        description = "System directories to persist.";
      };

      files = lib.mkOption {
        type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
        default = [];
        description = "System files to persist.";
      };

      data.directories = lib.mkOption {
        type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
        default = [];
        description = "User data directories to persist.";
      };

      data.files = lib.mkOption {
        type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
        default = [];
        description = "User data files to persist.";
      };

      cache.directories = lib.mkOption {
        type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
        default = [];
        description = "User cache directories to persist.";
      };

      cache.files = lib.mkOption {
        type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
        default = [];
        description = "User cache files to persist.";
      };
    };
  };
}
