{
  flake.nixosModules.localsend = {
    # LAN file sharing with firewall ports scoped to LocalSend.
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };
  };
}
