{ flakeModules, ... }:
{
  imports = [
    flakeModules.homeManager.profile-shell-maroun
    flakeModules.homeManager.profile-desktop-hyprland
  ];
  home.stateVersion = "24.11";
}
