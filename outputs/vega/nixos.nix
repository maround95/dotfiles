{ inputs, flakeModules, ... }:
{
  imports = [
    flakeModules.nixos.profile-common
    flakeModules.nixos.profile-development
    flakeModules.nixos.profile-desktop-hyprland
    flakeModules.nixos.homeManager

    flakeModules.nixos.plasma
    flakeModules.nixos.sshd

    inputs.hardware.nixosModules.common-cpu-amd
    inputs.hardware.nixosModules.common-cpu-amd-pstate
    inputs.hardware.nixosModules.common-cpu-amd-zenpower
    inputs.hardware.nixosModules.common-gpu-amd
    inputs.hardware.nixosModules.common-gpu-nvidia-nonprime
    inputs.disko.nixosModules.disko
    ./disko_config.nix
    ./local.nix
  ];

  home-manager.users = {
    maroun.imports = [ flakeModules.homeManager.vega-maroun ];
    root.imports = [ flakeModules.homeManager.vega-root ];
  };
}
