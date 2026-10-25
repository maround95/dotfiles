{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.profile-desktop-hyprland = {
    imports = [ home.hyprland home.profile-desktop-apps home.hyprland-apps ];
  };
}
