{ flakeModules, ... }:
{
  imports = [
    flakeModules.nixos.mango
  ];
}
