{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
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
}
