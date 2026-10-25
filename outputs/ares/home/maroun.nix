{ flakeModules, pkgs, ... }:
{
  users.users.maroun = {
    isNormalUser = true;
    name = "maroun";
    initialPassword = "password";
    group = "users";
    shell = pkgs.zsh;
  };

  home-manager.users.maroun = {
    imports = [
      flakeModules.homeManager.profile-shell-maroun
      flakeModules.homeManager.profile-desktop-hyprland
    ];
    home.stateVersion = "24.11";
  };
}
