{ ... }:
{
  flake.modules.nixos.desktop-shell = ./nixos.nix;
  flake.modules.homeManager.desktop-shell = ./home.nix;
}
