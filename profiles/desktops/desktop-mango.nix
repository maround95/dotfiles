{ config, ... }:
let
  inherit (config.flake.modules) nixos homeManager;
in
{
  flake.modules.nixos.profile-desktop-mango = {
    imports = [
      nixos.desktop-shell
      nixos.duxshell
      nixos.mango
    ];
  };
  flake.modules.homeManager.profile-desktop-mango = {
    imports = [
      homeManager.profile-desktop-apps
      homeManager.mango-apps
    ];
  };
}
