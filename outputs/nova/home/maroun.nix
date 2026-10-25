{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.nova-maroun = {
    imports = [
      home.profile-shell-maroun
      home.profile-desktop-hyprland
      home.profile-desktop-mango
      home.sops
    ];
    home.stateVersion = "26.11";
    custom.duxshell = {
      layout = "island";
      theming = "wallust";
    };
  };
}
