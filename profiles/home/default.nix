{ config, ... }:
let
  modules = config.flake.modules;
in
{
  flake.modules.homeManager.profile-base = ./base.nix;
  flake.modules.homeManager.profile-shell-maroun = import ./shell-maroun.nix modules;
  flake.modules.homeManager.profile-shell-root = import ./shell-root.nix modules;
  flake.modules.homeManager.profile-desktop-hyprland = import ./desktop-hyprland.nix modules;
  flake.modules.homeManager.profile-desktop-mango = import ./desktop-mango.nix modules;
  flake.modules.homeManager.profile-desktop-apps = import ./desktop-apps.nix modules;
  flake.modules.homeManager.profile-desktop-darwin = import ./desktop-darwin.nix modules;
  flake.modules.homeManager.profile-wsl = ./wsl.nix;
}
