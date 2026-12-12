{
  flake.nixosModules.hostLabyrinth = {
    config,
    lib,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    boot = {
      initrd = {
        availableKernelModules = ["xhci_pci" "nvme" "usb_storage" "sd_mod"];
        kernelModules = [];
        luks.devices."luks-52d75fd7-0a4f-49b1-9386-60b19cbbe0f5" = {
          device = "/dev/disk/by-uuid/52d75fd7-0a4f-49b1-9386-60b19cbbe0f5";

          # Allow TRIM/discard to pass through LUKS to the NVMe.
          allowDiscards = true;

          # TPM2 unlock if enrolled; falls back to passphrase until then.
          crypttabExtraOpts = ["tpm2-device=auto"];
        };
      };
      kernelModules = ["kvm-intel"];
      extraModulePackages = [];
    };

    fileSystems = {
      "/" = {
        device = "/dev/mapper/luks-52d75fd7-0a4f-49b1-9386-60b19cbbe0f5";
        fsType = "ext4";
        options = ["noatime"];
      };

      "/boot" = {
        device = "/dev/disk/by-uuid/5F2A-420C";
        fsType = "vfat";
        options = ["fmask=0077" "dmask=0077"];
      };
    };

    swapDevices = [];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
