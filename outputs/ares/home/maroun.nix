{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.ares-maroun = {
    imports = [ home.profile-shell-maroun home.profile-desktop-hyprland ];
    home.stateVersion = "24.11";
  };
}
