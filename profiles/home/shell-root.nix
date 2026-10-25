flakeModules:
{ pkgs, ... }:
{
  key = toString ./shell-root.nix;
  imports = [
    flakeModules.homeManager.profile-base
    flakeModules.homeManager.zsh
    flakeModules.homeManager.readline
  ];

  home.packages = with pkgs; [ ];
}
