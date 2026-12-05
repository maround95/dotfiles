{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.profile-shell-root = {
    imports = [ home.profile-base home.zsh home.readline ];
  };
}
