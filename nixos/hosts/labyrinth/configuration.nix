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

  flake.nixosModules.hostLabyrinth = {pkgs, ...}: {
    imports = [
      inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t480

      self.nixosModules.base
      self.nixosModules.general
      self.nixosModules.desktop
      self.nixosModules.niri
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
      loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 5;
        };
        efi.canTouchEfiVariables = true;
      };

      plymouth.enable = true;

      # Quiet boot; the LUKS prompt is drawn by plymouth.
      kernelParams = ["quiet"];

      initrd.systemd.tpm2.enable = true;
    };

    networking = {
      hostName = "labyrinth";
      networkmanager = {
        enable = true;
        wifi = {
          macAddress = "random";
          scanRandMacAddress = true;
        };
        ethernet.macAddress = "random";
      };
      firewall.enable = true;
    };

    # Default DNS from the ISP (DHCP). Can be changed manually
    # (for example from the Noctalia DNS Switcher widget).
    services = {
      resolved = {
        enable = true;
        settings.Resolve = {
          DNSSEC = "allow-downgrade";
          DNSOverTLS = "opportunistic";
        };
      };

      libinput = {
        enable = true;

        # ThinkPad trackpad/trackpoint.
        touchpad = {
          tapping = true;
          naturalScrolling = true;
        };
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

      # Noctalia uses power-profiles-daemon; keep TLP off explicitly.
      tlp.enable = false;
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

    # tpm2-tools / tpm2-tss for enrolling the LUKS key after the rebuild.
    security.tpm2.enable = true;

    # Host-specific build tuning.
    nix.settings = {
      max-jobs = 2;
      cores = 4;
      download-buffer-size = 268435456; # 256 MiB
    };

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 75;
    };

    system.stateVersion = "26.05";
  };
}
