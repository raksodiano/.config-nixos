{
  flake.nixosModules.office = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      # Office suite.
      libreoffice
      hunspell
      hunspellDicts.en_US
      hunspellDicts.es_ES
    ];
  };
}
