{ config, ... }:
{
  flake.modules = {
    nixos.vega = ./nixos.nix;
    homeManager.vega-maroun = ./home/maroun.nix;
    homeManager.vega-root = ./home/root.nix;
  };
  flake.nixosConfigurations.vega = config.flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ config.flake.modules.nixos.vega ];
  };
}
