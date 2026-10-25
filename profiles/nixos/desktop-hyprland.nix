flakeModules:
{ ... }:
{
  key = toString ./desktop-hyprland.nix;
  imports = [
    flakeModules.nixos.desktop-shell
    flakeModules.nixos.duxshell
    flakeModules.nixos.wayland
    flakeModules.nixos.hyprland
    flakeModules.nixos.greetd
    flakeModules.nixos.playerctld
    flakeModules.nixos.kdeconnect
    # flakeModules.nixos.flatpak
    flakeModules.nixos.avahi
  ];
}
