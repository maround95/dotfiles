{ config, ... }:
let
  modules = config.flake.modules;
in
{
  flake.modules.nixos.nova = { inputs, ... }: {
    imports = [
      modules.nixos.profile-common
      modules.nixos.profile-laptop
      modules.nixos.profile-development
      modules.nixos.profile-desktop-hyprland
      modules.nixos.profile-desktop-mango
      modules.nixos.homeManager

      modules.nixos.steam
      modules.nixos.sshd
      modules.nixos.plasma
      modules.nixos.sway
      modules.nixos.zram-swap

      inputs.disko.nixosModules.disko
      ./disko_config.nix
      ./FA401EA
      ./local.nix
    ];

    home-manager.users = {
      maroun.imports = [ modules.homeManager.nova-maroun ];
      root.imports = [ modules.homeManager.nova-root ];
    };
  };
}
