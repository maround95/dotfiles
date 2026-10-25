{ config, ... }:
let
  modules = config.flake.modules;
in
{
  flake.modules.nixos.ares = { inputs, ... }: {
    imports = [
      modules.nixos.profile-common
      modules.nixos.profile-laptop
      modules.nixos.profile-development
      modules.nixos.profile-desktop-hyprland
      modules.nixos.homeManager

      modules.nixos.steam
      modules.nixos.ollama
      modules.nixos.sshd
      modules.nixos.plasma
      modules.nixos.sway

      inputs.disko.nixosModules.disko
      ./disko_config.nix
      ./l5p-16ach6h
      ./local.nix
    ];

    home-manager.users = {
      maroun.imports = [ modules.homeManager.ares-maroun ];
      root.imports = [ modules.homeManager.ares-root ];
    };
  };
}
