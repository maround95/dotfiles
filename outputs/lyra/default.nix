{ config, ... }:
{
  flake.modules = {
    darwin.lyra = ./darwin.nix;
    homeManager.lyra-mdeeb = ./home/mdeeb.nix;
  };
  flake.darwinConfigurations.lyra = config.flake.lib.core.mkDarwinOutput {
    system = "aarch64-darwin";
    modules = [ config.flake.modules.darwin.lyra ];
  };
}
