{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.profile-desktop-apps = {
    imports = [
      home.desktop-shell
      home.duxshell
      home.dunst
      home.awww
      home.swayosd
      home.rofi
      home.waybar
      home.wlogout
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
