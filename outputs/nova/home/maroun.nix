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
      flakeModules.homeManager.profile-desktop-mango
      flakeModules.homeManager.sops
    ];
    home.stateVersion = "26.11";
    custom.duxshell = {
      layout = "island";
      theming = "wallust";
    };
  };
}
