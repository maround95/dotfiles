flakeModules:
{ ... }:
{
  key = toString ./desktop-mango.nix;
  imports = [
    flakeModules.nixos.desktop-shell
    flakeModules.nixos.duxshell
    flakeModules.nixos.mango
  ];
}
