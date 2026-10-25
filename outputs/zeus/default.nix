{ config, ... }:
{
  imports = [ ./nixos.nix ./home/maroun.nix ./home/root.nix ];
  flake.nixosConfigurations.zeus = config.flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ config.flake.modules.nixos.zeus ];
  };
}
