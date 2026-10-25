{ flakeModules, ... }:
{
  imports = [ flakeModules.homeManager.profile-shell-root ];
  home.stateVersion = "24.11";
}
