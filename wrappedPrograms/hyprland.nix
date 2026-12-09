# Hyprland config bridge.
# The compositor is enabled via programs.hyprland in nixos/features/desktop.nix.
# Config files are exposed as packages and linked into ~/.config/hypr via hjem.
{
  inputs,
  self,
  lib,
  ...
}: {
  perSystem = {pkgs, ...}: let
    hyprConf = pkgs.writeText "hyprland.conf" (builtins.readFile ./hyprland/hyprland.conf);
    # Default wallpaper; user can replace the file at ~/Pictures/Wallpapers/default.jpg
    # or edit this config.
    hyprpaperConf = pkgs.writeText "hyprpaper.conf" ''
      preload = ~/Pictures/Wallpapers/lit-up-sky.png
      wallpaper = eDP-1,~/Pictures/Wallpapers/lit-up-sky.png
      splash = false
      ipc = on
    '';
  in {
    packages.hyprland-config = pkgs.runCommand "hyprland-config" {} ''
      mkdir -p $out/share/hyprland
      cp ${hyprConf} $out/share/hyprland/hyprland.conf
      cp ${hyprpaperConf} $out/share/hyprland/hyprpaper.conf
    '';
  };
}
