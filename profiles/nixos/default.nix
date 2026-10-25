{ ... }:
{
  imports = [
    ./common.nix
    ./development.nix
    ./development-docker.nix
    ./desktop-hyprland.nix
    ./desktop-mango.nix
  ];
  flake.modules.nixos.profile-laptop = ./laptop.nix;
}
