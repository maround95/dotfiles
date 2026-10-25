{ ... }:
{
  flake.modules.nixos.sudo = { flakeModules, ... }: {
    imports = [ flakeModules.nixos.primary-user ];

    security.sudo = {
      enable = true;
      wheelNeedsPassword = false;
    };

    custom.primaryUserExtraGroups = [ "wheel" ];
  };
}
