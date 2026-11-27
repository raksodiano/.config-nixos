{
  # File and volume encryption tools.
  flake.nixosModules.encryption = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      cryptomator # encrypted vaults for cloud/synced folders
      veracrypt   # encrypted disks, partitions, and containers
    ];
  };
}
