{
  flake.nixosModules.messaging = {
    pkgs,
    inputs,
    ...
  }: let
    spkgs = inputs.nixpkgs-stable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    environment.systemPackages = [
      spkgs.telegram-desktop
      pkgs.slack
      pkgs.thunderbird # mail/calendar
    ];
  };
}
