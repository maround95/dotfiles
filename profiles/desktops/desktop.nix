{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.profile-desktop = {
    imports = [
      home.duxshell
      home.kitty
      home.firefox
      home.brave
      home.discord
      home.xdg-desktop
      home.theme
      home.wallust
      home.desktop-tools
    ];
  };
}
