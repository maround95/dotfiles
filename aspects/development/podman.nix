{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.podman = { pkgs, ... }: {
    imports = [ nixos.primary-user ];

    virtualisation = {
      containers.enable = true;

      podman = {
        enable = true;
        dockerCompat = false;
        defaultNetwork.settings.dns_enabled = true;
      };
    };

    users.groups.podman = { };

    custom.primaryUserExtraGroups = [ "podman" ];

    environment.systemPackages = with pkgs; [
      dive
      podman-tui
      podman-compose
    ];
  };
}
