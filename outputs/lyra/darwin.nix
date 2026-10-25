{ config, ... }:
let
  modules = config.flake.modules;
in
{
  flake.modules.darwin.lyra = {
    imports = [
      modules.darwin.homeManager
      modules.darwin.kanata
      modules.darwin.sops
      ./local.nix
    ];

    home-manager.users.mdeeb.imports = [ modules.homeManager.lyra-mdeeb ];
  };
}
