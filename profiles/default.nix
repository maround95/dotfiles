{ ... }:
{
  imports = [
    ./base/nixos-common.nix
    ./development/development.nix
    ./desktops/desktop-hyprland.nix
    ./desktops/desktop-mango.nix
    ./desktops/desktop-apps.nix
    ./desktops/desktop-darwin.nix
    ./shell/shell-maroun.nix
    ./shell/shell-root.nix
  ];
  flake.modules.nixos.profile-laptop = ./base/nixos-laptop.nix;
  flake.modules.homeManager.profile-base = ./base/home-base.nix;
  flake.modules.homeManager.profile-wsl = ./base/home-wsl.nix;
}
