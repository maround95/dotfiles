{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.docker = { pkgs, ... }: {
    imports = [ nixos.primary-user ];

    virtualisation = {
      containers.enable = true;
      docker.enable = true;
    };

    custom.primaryUserExtraGroups = [ "docker" ];

    environment.systemPackages = with pkgs; [
      docker-compose
    ];
  };
}
