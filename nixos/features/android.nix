{
  flake.nixosModules.android = {pkgs, ...}: {
    # ADB/fastboot access for device debugging, flashing, and bootloader tasks.
    environment.systemPackages = with pkgs; [
      android-tools
      scrcpy
    ];
  };
}
