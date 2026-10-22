{ flakeModules, ... }:
{
  imports = [
    flakeModules.nixos.desktop-shell
    flakeModules.nixos.duxshell
    flakeModules.nixos.mango
  ];
}
