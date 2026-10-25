{
  config,
  ...
}:
{
  flake.darwinConfigurations.lyra = config.flake.lib.core.mkDarwinOutput {
    name = "lyra";
    system = "aarch64-darwin";
    homes.mdeeb = ./home/mdeeb.nix;
    modules = [
      config.flake.modules.darwin.homeManager
      config.flake.modules.darwin.kanata
      config.flake.modules.darwin.sops

      ./local.nix
    ];
  };
}
