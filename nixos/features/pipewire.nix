{
  flake.nixosModules.pipewire = {pkgs, ...}: {
    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
      wireplumber.extraConfig."10-bluez-autoswitch" = {
        "wireplumber.settings" = {
          "bluetooth.autoswitch-to-headset-profile" = true;
        };
      };
    };

    environment.systemPackages = with pkgs; [
      pavucontrol
    ];
  };
}
