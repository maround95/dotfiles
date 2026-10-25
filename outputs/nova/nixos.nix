{ inputs, flakeModules, ... }:
{
  imports = [
    flakeModules.nixos.profile-common
    flakeModules.nixos.profile-laptop
    flakeModules.nixos.profile-development
    flakeModules.nixos.profile-desktop-hyprland
    flakeModules.nixos.profile-desktop-mango
    flakeModules.nixos.homeManager

    flakeModules.nixos.steam
    flakeModules.nixos.sshd
    flakeModules.nixos.plasma
    flakeModules.nixos.sway
    flakeModules.nixos.zram-swap

    inputs.disko.nixosModules.disko
    ./disko_config.nix
    ./FA401EA
    ./local.nix
  ];

  home-manager.users = {
    maroun.imports = [ flakeModules.homeManager.nova-maroun ];
    root.imports = [ flakeModules.homeManager.nova-root ];
  };
}
