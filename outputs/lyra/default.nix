{
  config,
  ...
}:
{
  flake.darwinConfigurations.lyra = config.flake.lib.core.mkDarwinOutput {
    name = "lyra";
    system = "aarch64-darwin";
    modules = [
      config.flake.modules.darwin.homeManager
      config.flake.modules.darwin.kanata
      config.flake.modules.darwin.sops

      ./local.nix
      ./home/mdeeb.nix
    ];
  };
}
