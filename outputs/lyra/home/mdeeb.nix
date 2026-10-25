{ flakeModules, ... }:
{
  home-manager.users.mdeeb = {
    imports = [
      flakeModules.homeManager.profile-shell-maroun
      flakeModules.homeManager.profile-desktop-darwin
      flakeModules.homeManager.misc-tools
      flakeModules.homeManager.sops
    ];
    home.stateVersion = "26.11";
  };
}
