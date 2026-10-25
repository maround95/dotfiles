{ config, ... }:
{
  flake.modules = {
    nixos.nova = ./nixos.nix;
    homeManager.nova-maroun = ./home/maroun.nix;
    homeManager.nova-root = ./home/root.nix;
  };
  flake.nixosConfigurations.nova = config.flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ config.flake.modules.nixos.nova ];
  };
}
