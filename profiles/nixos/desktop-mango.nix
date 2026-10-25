{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.profile-desktop-mango = {
    imports = [ nixos.desktop-shell nixos.duxshell nixos.mango ];
  };
}
