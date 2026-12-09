{
  # Proton VPN tools.
  flake.nixosModules.proton = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.proton-vpn
      pkgs.proton-vpn-cli
      pkgs.wireguard-tools
      pkgs.openvpn
    ];
  };
}
