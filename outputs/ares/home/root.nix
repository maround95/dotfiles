modules:
{ pkgs, ... }:
{
  users.users.root.shell = pkgs.zsh;
  home-manager.users.root = {
    imports = [ modules.homeManager.profile-shell-root ];
    home.stateVersion = "24.11";
  };
}
