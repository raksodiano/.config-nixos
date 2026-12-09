{
  flake.nixosModules.localsend = {
    # LocalSend file sharing.
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };
  };
}
