{
  flake.nixosModules.gaming = {
    pkgs,
    ...
  }: {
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
      # RetroArch cores are pinned here because the online updater is disabled.
      # PSX/PS2 cores need BIOS files in ~/.config/retroarch/system/.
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
