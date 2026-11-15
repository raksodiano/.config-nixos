{
  flake.nixosModules.base = {lib, ...}: {
    options.preferences = {
      user.name = lib.mkOption {
        type = lib.types.str;
        default = "raksodiano";
        description = "Main user of the system.";
      };
    };
  };
}
