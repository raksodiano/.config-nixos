# Hyprland config bridge.
# The compositor is enabled via programs.hyprland in nixos/features/desktop.nix.
# Config files are exposed as packages and linked into ~/.config/hypr via hjem.
{...}: {
  perSystem = {pkgs, ...}: let
    hyprConf = pkgs.writeText "hyprland.conf" (builtins.readFile ./hyprland/hyprland.conf);
    hyprLiveConf = pkgs.writeText "hyprland.live.conf" (builtins.readFile ./hyprland/hyprland.live.conf);
    hyprLuaConf = pkgs.writeText "hyprland.lua" (builtins.readFile ./hyprland/hyprland.lua);
    hyprpaperConf = pkgs.writeText "hyprpaper.conf" (builtins.readFile ./hyprland/hyprpaper.conf);
  in {
    packages.hyprland-config = pkgs.runCommand "hyprland-config" {} ''
      mkdir -p $out/share/hyprland
      cp ${hyprConf} $out/share/hyprland/hyprland.conf
      cp ${hyprLiveConf} $out/share/hyprland/hyprland.live.conf
      cp ${hyprLuaConf} $out/share/hyprland/hyprland.lua
      cp ${hyprpaperConf} $out/share/hyprland/hyprpaper.conf
    '';
  };
}
