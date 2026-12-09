{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.labyrinth = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.hostLabyrinth
    ];
    specialArgs = {inherit inputs;};
  };

  flake.nixosModules.hostLabyrinth = {
    pkgs,
    lib,
    ...
  }: {
    imports = [
      inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t480

      self.nixosModules.base
      self.nixosModules.general
      self.nixosModules.desktop
      self.nixosModules.gnome
      self.nixosModules.vscodium
      self.nixosModules.emacs

      self.nixosModules.power
      self.nixosModules.fingerprint
      self.nixosModules.security
      self.nixosModules.passwordStore
      self.nixosModules.encryption

      self.nixosModules.messaging
      self.nixosModules.proton
      self.nixosModules.syncthing
      self.nixosModules.remote
      self.nixosModules.media
      self.nixosModules.gaming
      self.nixosModules.obs

      self.nixosModules.flatpak
      self.nixosModules.podman
      self.nixosModules.llama-cpp

      self.nixosModules.localsend
      self.nixosModules.appimage
      self.nixosModules.android
      self.nixosModules.office
    ];

    boot = {
      loader.systemd-boot.enable = true;
      loader.systemd-boot.configurationLimit = 5;
      loader.efi.canTouchEfiVariables = true;

      plymouth.enable = true;

      # Quiet boot with Plymouth.
      kernelParams = ["quiet"];

      initrd.systemd.tpm2.enable = true;
    };

    networking = {
      hostName = "labyrinth";
      networkmanager.enable = true;
      networkmanager.wifi.macAddress = "random";
      networkmanager.wifi.scanRandMacAddress = true;
      networkmanager.ethernet.macAddress = "random";
      firewall.enable = true;
    };

    # Use DHCP DNS.
    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNSSEC = "allow-downgrade";
        DNSOverTLS = "opportunistic";
      };
    };

    hardware = {
      enableRedistributableFirmware = true;

      bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings = {
          General = {
            Discoverable = "false";
            DiscoverableTimeout = "0";
          };
          Policy = {
            AutoEnable = "true";
          };
        };
      };

      graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
        ];
      };
    };

    services = {
      libinput.enable = true;

      # Touchpad/trackpoint settings.
      libinput.touchpad = {
        tapping = false;
        naturalScrolling = false;
      };

      fstrim.enable = true;

      printing = {
        enable = true;
        listenAddresses = ["localhost:631"];
        browsing = false;
        defaultShared = false;
        allowFrom = ["localhost"];
        startWhenNeeded = true;
      };
    };

    # TPM2 tools for LUKS enrollment.
    security.tpm2.enable = true;

    # Build tuning.
    nix.settings = {
      max-jobs = 2;
      cores = 4;
      download-buffer-size = 268435456; # 256 MiB
    };

    # Use power-profiles-daemon; keep TLP off.
    services.tlp.enable = false;

    # Disk swap fallback (zram preferred).
    swapDevices = [
      {
        device = "/swapfile";
        size = 16 * 1024; # 16 GiB
        priority = 10;
      }
    ];

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 75;
      priority = 100;
    };

    # Use systemd-oomd for memory pressure.
    services.earlyoom.enable = false;
    systemd.oomd.enable = true;

    system.stateVersion = "26.05";
  };
}
