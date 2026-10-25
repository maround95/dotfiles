{ inputs, flakeModules, ... }:
{
  imports = [
    flakeModules.nixos.profile-common
    flakeModules.nixos.profile-laptop
    flakeModules.nixos.profile-development
    flakeModules.nixos.profile-desktop-hyprland
    flakeModules.nixos.homeManager

    flakeModules.nixos.steam
    flakeModules.nixos.ollama
    flakeModules.nixos.sshd
    flakeModules.nixos.plasma
    flakeModules.nixos.sway

    inputs.disko.nixosModules.disko
    ./disko_config.nix
    ./l5p-16ach6h
    ./local.nix
  ];

  home-manager.users = {
    maroun.imports = [ flakeModules.homeManager.ares-maroun ];
    root.imports = [ flakeModules.homeManager.ares-root ];
  };
}
