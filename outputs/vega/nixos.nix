{ config, ... }:
let
  modules = config.flake.modules;
in
{
  flake.modules.nixos.vega = { inputs, ... }: {
    imports = [
      modules.nixos.profile-common
      modules.nixos.profile-development
      modules.nixos.profile-desktop-hyprland
      modules.nixos.homeManager

      modules.nixos.plasma
      modules.nixos.sshd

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
      maroun.imports = [ modules.homeManager.vega-maroun ];
      root.imports = [ modules.homeManager.vega-root ];
    };
  };
}
