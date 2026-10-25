flakeModules:
{ ... }:
{
  key = toString ./desktop-mango.nix;
  imports = [
    flakeModules.homeManager.profile-desktop-apps
    flakeModules.homeManager.mango-apps
  ];
}
