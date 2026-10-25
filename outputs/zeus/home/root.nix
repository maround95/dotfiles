{ flakeModules, ... }:
{
  imports = [ flakeModules.homeManager.profile-shell-root ];
  home.stateVersion = "25.11";
}
