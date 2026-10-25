{ config, ... }:
{
  flake.modules = {
    nixos.ares = ./nixos.nix;
    homeManager.ares-maroun = ./home/maroun.nix;
    homeManager.ares-root = ./home/root.nix;
  };
  flake.nixosConfigurations.ares = config.flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ config.flake.modules.nixos.ares ];
  };
}
