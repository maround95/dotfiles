modules:
{ ... }:
{
  home-manager.users.mdeeb = {
    imports = [
      modules.homeManager.profile-shell-maroun
      modules.homeManager.profile-desktop-darwin
      modules.homeManager.misc-tools
      modules.homeManager.sops
    ];
    home.stateVersion = "26.11";
  };
}
