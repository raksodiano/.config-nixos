{...}: {
  perSystem = {pkgs, ...}: {
    packages.screenshot = pkgs.writeShellApplication {
      name = "screenshot";
      runtimeInputs = with pkgs; [
        coreutils
        findutils
        fuzzel
        grim
        imv
        libnotify
        satty
        slurp
        wl-clipboard
        xdg-utils
      ];
      text = builtins.readFile ./screenshot/screenshot.sh;
    };
  };
}
