{ config, ... }:
{
  flake.modules.homeManager.nova-root = {
    imports = [ config.flake.modules.homeManager.profile-shell-root ];
    home.stateVersion = "24.11";
  };
}
