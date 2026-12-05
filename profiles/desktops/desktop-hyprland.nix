{ config, ... }:
let
  inherit (config.flake.modules) nixos homeManager;
in
{
  # Register both sides together; selecting either remains explicit.
  flake.modules.nixos.profile-desktop-hyprland = {
    imports = [
      nixos.desktop-shell
      nixos.duxshell
      nixos.wayland
      nixos.hyprland
      nixos.greetd
      nixos.playerctld
      nixos.kdeconnect
      # nixos.flatpak
      nixos.avahi
    ];
  };
  flake.modules.homeManager.profile-desktop-hyprland = {
    imports = [
      homeManager.hyprland
      homeManager.profile-desktop-apps
      homeManager.hyprland-apps
    ];
  };
}
