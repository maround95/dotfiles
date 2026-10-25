{ config, ... }:
let
  modules = config.flake.modules;
in
{
  flake.modules.nixos.profile-common = import ./common.nix modules;
  flake.modules.nixos.profile-laptop = ./laptop.nix;
  flake.modules.nixos.profile-development = import ./development.nix modules;
  flake.modules.nixos.profile-development-docker = import ./development-docker.nix modules;
  flake.modules.nixos.profile-desktop-hyprland = import ./desktop-hyprland.nix modules;
  flake.modules.nixos.profile-desktop-mango = import ./desktop-mango.nix modules;
}
