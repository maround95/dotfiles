{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.zeus-maroun = {
    imports = [ home.profile-shell-maroun home.profile-desktop-hyprland ];
    home.stateVersion = "25.11";
  };
}
