{ inputs, flakeModules, ... }:
{
  imports = [
    flakeModules.nixos.profile-common
    flakeModules.nixos.profile-development-docker
    flakeModules.nixos.profile-desktop-hyprland
    flakeModules.nixos.homeManager

    flakeModules.nixos.plasma
    flakeModules.nixos.sshd
    flakeModules.nixos.zram-swap

    inputs.hardware.nixosModules.common-cpu-intel
    inputs.hardware.nixosModules.common-gpu-intel
    inputs.disko.nixosModules.disko
    ./disko_config.nix
    ./local.nix
  ];

  home-manager.users = {
    maroun.imports = [ flakeModules.homeManager.zeus-maroun ];
    root.imports = [ flakeModules.homeManager.zeus-root ];
  };
}
