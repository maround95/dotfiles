{ flakeModules, pkgs, ... }:
{
  users.users.root.shell = pkgs.zsh;
  home-manager.users.root = {
    imports = [ flakeModules.homeManager.profile-shell-root ];
    home.stateVersion = "25.11";
  };
}
