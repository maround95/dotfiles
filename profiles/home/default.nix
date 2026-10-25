{ ... }:
{
  imports = [
    ./shell-maroun.nix
    ./shell-root.nix
    ./desktop-hyprland.nix
    ./desktop-mango.nix
    ./desktop-apps.nix
    ./desktop-darwin.nix
  ];
  flake.modules.homeManager.profile-base = ./base.nix;
  flake.modules.homeManager.profile-wsl = ./wsl.nix;
}
