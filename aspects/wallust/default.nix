{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.wallust = {
    imports = [ home.desktop-shell home.theme ./home.nix ];
  };
}
