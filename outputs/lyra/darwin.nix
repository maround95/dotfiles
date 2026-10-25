{ flakeModules, ... }:
{
  imports = [
    flakeModules.darwin.homeManager
    flakeModules.darwin.kanata
    flakeModules.darwin.sops
    ./local.nix
  ];

  home-manager.users.mdeeb.imports = [ flakeModules.homeManager.lyra-mdeeb ];
}
