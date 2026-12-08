{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.labyrinth = inputs.nixpkgs-stable.lib.nixosSystem {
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

      # Quiet boot; the LUKS prompt is drawn by plymouth.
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

    # Default DNS from the ISP (DHCP). Can be changed manually
    # (for example from the Noctalia DNS Switcher widget).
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

      # ThinkPad trackpad/trackpoint.
      libinput.touchpad = {
        tapping = true;
        naturalScrolling = true;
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

    # tpm2-tools / tpm2-tss for enrolling the LUKS key after the rebuild.
    security.tpm2.enable = true;

    # Host-specific build tuning.
    nix.settings = {
      max-jobs = 2;
      cores = 4;
      download-buffer-size = 268435456; # 256 MiB
    };

    # Noctalia uses power-profiles-daemon; keep TLP off explicitly.
    services.tlp.enable = false;

    # Disk swap as safety net; zram stays preferred for compressed fast swap.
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
      memoryPercent = 25;
      priority = 100;
    };

    # Kill memory-hogging processes early to keep the desktop responsive.
    services.earlyoom = {
      enable = true;
      freeMemThreshold = 5;
      freeSwapThreshold = 10;
      enableNotifications = true;
    };

    system.stateVersion = "26.05";
  };
}
