{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.wallust = {
    imports = [ home.theme ./wallust-home.nix ];
  };
}
