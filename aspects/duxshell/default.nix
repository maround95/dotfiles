{ ... }:
{
  flake.modules.nixos.duxshell = ./nixos.nix;
  flake.modules.homeManager.duxshell = ./home.nix;
}
