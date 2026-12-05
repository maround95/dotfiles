{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.profile-desktop-darwin = {
    imports = [ home.aerospace home.kitty home.firefox home.theme ];
  };
}
