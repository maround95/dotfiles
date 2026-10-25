{ flakeModules, ... }:
{
  imports = [
    flakeModules.homeManager.profile-desktop-apps
    flakeModules.homeManager.mango-apps
  ];
}
