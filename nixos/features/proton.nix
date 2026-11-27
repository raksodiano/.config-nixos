{
  # Noctalia proton plugins need CLI >= 1.0.5; nixpkgs ships 1.0.1.
  flake.nixosModules.proton = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.proton-vpn
      pkgs.proton-vpn-cli
      pkgs.wireguard-tools
      pkgs.openvpn
    ];
  };
}
