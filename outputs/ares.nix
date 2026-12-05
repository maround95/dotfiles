{ config, inputs, lib, ... }:
let
  modules = config.flake.modules;
in
{
  flake.nixosConfigurations.ares =
    assert lib.assertMsg (
      !(modules.nixos ? ares)
      && !(modules.homeManager ? ares-maroun)
      && !(modules.homeManager ? ares-root)
    ) ''
      Ares composition is inline in outputs/ares.nix.
      Migrate private host/user contributions to secrets.nixosModules.ares and
      secrets.homeManagerModules.ares-<user>; share public composition through profiles.
    '';
    config.flake.lib.core.mkNixosOutput {
      system = "x86_64-linux";
      modules = [
        {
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
            ./ares/ares-disks.nix
            ./ares/l5p-16ach6h
            ./ares/ares-overrides.nix
            (inputs.secrets.nixosModules.ares or { })
          ];

          networking.hostName = "ares";
          system.stateVersion = "24.11";

          home-manager.users = {
            maroun = {
              imports = [
                modules.homeManager.profile-shell-maroun
                modules.homeManager.profile-desktop-hyprland
                (inputs.secrets.homeManagerModules.ares-maroun or { })
              ];
              home.stateVersion = "24.11";
            };
            root = {
              imports = [
                modules.homeManager.profile-shell-root
                (inputs.secrets.homeManagerModules.ares-root or { })
              ];
              home.stateVersion = "24.11";
            };
          };
        }
      ];
    };
}
