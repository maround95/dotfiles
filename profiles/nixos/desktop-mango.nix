{ flakeModules, ... }:
{
  imports = [
    flakeModules.nixos.desktop-shell
    flakeModules.nixos.mango
  ];
}
