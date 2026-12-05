{ config, inputs, lib, ... }:
let
  modules = config.flake.modules;
in
{
  flake.nixosConfigurations.nova =
    assert lib.assertMsg (
      !(modules.nixos ? nova)
      && !(modules.homeManager ? nova-maroun)
      && !(modules.homeManager ? nova-root)
    ) ''
      Nova composition is inline in outputs/nova.nix.
      Migrate private host/user contributions to secrets.nixosModules.nova and
      secrets.homeManagerModules.nova-<user>; share public composition through profiles.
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
            modules.nixos.profile-desktop-mango
            modules.nixos.homeManager

            modules.nixos.steam
            modules.nixos.sshd
            modules.nixos.plasma
            modules.nixos.sway
            modules.nixos.zram-swap

            inputs.disko.nixosModules.disko
            ./nova/nova-disks.nix
            ./nova/FA401EA
            ./nova/nova-overrides.nix
            (inputs.secrets.nixosModules.nova or { })
          ];

          networking.hostName = "nova";
          system.stateVersion = "26.11";

          home-manager.users = {
            maroun = {
              imports = [
                modules.homeManager.profile-shell-maroun
                modules.homeManager.profile-desktop-hyprland
                modules.homeManager.mango-apps
                modules.homeManager.sops
                ./nova/nova-maroun-overrides.nix
                (inputs.secrets.homeManagerModules.nova-maroun or { })
              ];
              home.stateVersion = "26.11";
            };
            root = {
              imports = [
                modules.homeManager.profile-shell-root
                (inputs.secrets.homeManagerModules.nova-root or { })
              ];
              home.stateVersion = "26.11";
            };
          };
        }
      ];
    };
}
