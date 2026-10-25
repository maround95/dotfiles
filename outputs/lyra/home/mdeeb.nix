{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.lyra-mdeeb = {
    imports = [
      home.profile-shell-maroun
      home.profile-desktop-darwin
      home.misc-tools
      home.sops
    ];
    home.stateVersion = "26.11";
  };
}
