{ config, ... }:
{
  imports = [ ./nixos.nix ./home/maroun.nix ./home/root.nix ];
  flake.nixosConfigurations.ares = config.flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ config.flake.modules.nixos.ares ];
  };
}
