{inputs, ...}: {
  flake.nixosModules.extra_sops = {config, ...}: {
    imports = [
      inputs.sops-nix.nixosModules.sops
    ];

    sops = {
      defaultSopsFile = ../../secrets/secrets.yaml;
      age.keyFile = "/home/${config.preferences.user.name}/.config/sops/age/keys.txt";

      # Example:
      # sops.secrets."example/api-key" = {
      #   owner = config.preferences.user.name;
      # };
    };
  };
}
