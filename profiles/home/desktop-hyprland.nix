flakeModules:
{ ... }:
{
  key = toString ./desktop-hyprland.nix;
  imports = [
    flakeModules.homeManager.hyprland
    flakeModules.homeManager.profile-desktop-apps
    flakeModules.homeManager.hyprland-apps
  ];
}
