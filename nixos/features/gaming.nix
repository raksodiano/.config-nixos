{
  flake.nixosModules.gaming = {
    pkgs,
    lib,
    ...
  }: {
    hardware.graphics = {
      enable = lib.mkDefault true;
      enable32Bit = lib.mkDefault true;
    };

    programs = {
      gamemode.enable = true;
      gamescope.enable = true;
      steam = {
        enable = true;
        protontricks.enable = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
      };
    };

    environment.systemPackages = with pkgs; [
      steam-run
      lutris
      heroic
      prismlauncher
      mangohud
      dxvk
      openra
      openarena
      godot
      # Cores elegidos explícitamente: el Online Updater de RetroArch
      # está deshabilitado en nixpkgs (--disable-update_cores), así que
      # los cores se fijan aquí. PSX/PS2 necesitan BIOS propia en
      # ~/.config/retroarch/system/ (no se distribuye).
      (retroarch.withCores (
        cores:
          with cores; [
            fceumm
            bsnes
            gambatte
            mgba
            swanstation
            pcsx2
            dolphin
            beetle-ngp
          ]
      ))
    ];
  };
}
