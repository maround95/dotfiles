modules:
{ pkgs, ... }:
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
      modules.homeManager.profile-shell-maroun
      modules.homeManager.profile-desktop-hyprland
      modules.homeManager.profile-desktop-mango
      modules.homeManager.sops
    ];
    home.stateVersion = "26.11";
    custom.duxshell = {
      layout = "island";
      theming = "wallust";
    };
  };
}
