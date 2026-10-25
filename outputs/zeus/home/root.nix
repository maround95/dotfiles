{ config, ... }:
{
  flake.modules.homeManager.zeus-root = {
    imports = [ config.flake.modules.homeManager.profile-shell-root ];
    home.stateVersion = "25.11";
  };
}
