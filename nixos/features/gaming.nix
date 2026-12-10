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
        # protontricks.enable = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
      };
    };

    environment.systemPackages = with pkgs; [
      steam-run
      # lutris
      # heroic
      prismlauncher
      mangohud
      dxvk
      openra
      openarena
      # (retroarch.withCores (
      #   cores:
      #     with cores; [
      #       fceumm
      #       bsnes
      #       gambatte
      #       mgba
      #       swanstation
      #       pcsx2
      #       dolphin
      #       beetle-ngp
      #     ]
      # ))
    ];
  };
}
