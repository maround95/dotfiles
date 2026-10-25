{ ... }:
{
  flake.modules.nixos.docker = { pkgs, flakeModules, ... }: {
    imports = [ flakeModules.nixos.primary-user ];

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
