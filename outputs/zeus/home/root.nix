modules:
{ pkgs, ... }:
{
  users.users.root.shell = pkgs.zsh;
  home-manager.users.root = {
    imports = [ modules.homeManager.profile-shell-root ];
    home.stateVersion = "25.11";
  };
}
