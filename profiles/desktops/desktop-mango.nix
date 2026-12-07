{ config, ... }:
let
  inherit (config.flake.modules) nixos homeManager;
in
{
  flake.modules.nixos.profile-desktop-mango = {
    imports = [
      nixos.wayland
      nixos.xdg-portals
      nixos.duxshell
      nixos.mango
      nixos.greetd
      nixos.playerctld
      nixos.kdeconnect
      nixos.avahi
    ];
  };
  flake.modules.homeManager.profile-desktop-mango = {
    imports = [
      homeManager.profile-desktop
      homeManager.mango-apps
    ];
  };
}
