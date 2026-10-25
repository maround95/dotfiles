{ config, ... }:
let
  modules = config.flake.modules;
in
{
  flake.modules.nixos.zeus = { inputs, ... }: {
    imports = [
      modules.nixos.profile-common
      modules.nixos.profile-development-docker
      modules.nixos.profile-desktop-hyprland
      modules.nixos.homeManager

      modules.nixos.plasma
      modules.nixos.sshd
      modules.nixos.zram-swap

      inputs.hardware.nixosModules.common-cpu-intel
      inputs.hardware.nixosModules.common-gpu-intel
      inputs.disko.nixosModules.disko
      ./disko_config.nix
      ./local.nix
    ];

    home-manager.users = {
      maroun.imports = [ modules.homeManager.zeus-maroun ];
      root.imports = [ modules.homeManager.zeus-root ];
    };
  };
}
