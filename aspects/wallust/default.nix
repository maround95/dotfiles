{ config, ... }:
{
  flake.modules.homeManager.wallust = import ./home.nix config.flake.modules;
}
