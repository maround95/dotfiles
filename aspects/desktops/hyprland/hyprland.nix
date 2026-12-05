{ config, ... }:
{
  flake.modules.nixos.hyprland = {
    imports = [
      config.flake.modules.nixos.desktop-default-session
      ./hyprland-nixos.nix
    ];
  };
  flake.modules.homeManager.hyprland = ./hyprland-home.nix;
  flake.modules.homeManager.hyprland-apps = ./hyprland-apps.nix;
}
