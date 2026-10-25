{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.profile-desktop-mango = {
    imports = [ home.profile-desktop-apps home.mango-apps ];
  };
}
