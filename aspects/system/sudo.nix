{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.sudo = {
    imports = [ nixos.primary-user ];

    security.sudo = {
      enable = true;
      wheelNeedsPassword = false;
    };

    custom.primaryUserExtraGroups = [ "wheel" ];
  };
}
