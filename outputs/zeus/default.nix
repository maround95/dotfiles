{ config, ... }:
{
  flake.modules = {
    nixos.zeus = ./nixos.nix;
    homeManager.zeus-maroun = ./home/maroun.nix;
    homeManager.zeus-root = ./home/root.nix;
  };
  flake.nixosConfigurations.zeus = config.flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ config.flake.modules.nixos.zeus ];
  };
}
