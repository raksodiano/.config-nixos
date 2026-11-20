{
  flake.nixosModules.office = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      # Stable office suite.
      libreoffice-still
      hunspell
      hunspellDicts.en_US
      hunspellDicts.es_ES
    ];
  };
}
