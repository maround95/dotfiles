{ config, inputs, lib, ... }:
let
  modules = config.flake.modules;
in
{
  flake.nixosConfigurations.zeus =
    assert lib.assertMsg (
      !(modules.nixos ? zeus)
      && !(modules.homeManager ? zeus-maroun)
      && !(modules.homeManager ? zeus-root)
    ) ''
      Zeus composition is inline in outputs/zeus.nix.
      Migrate private host/user contributions to secrets.nixosModules.zeus and
      secrets.homeManagerModules.zeus-<user>; share public composition through profiles.
    '';
    config.flake.lib.core.mkNixosOutput {
      system = "x86_64-linux";
      modules = [
        {
          imports = [
            modules.nixos.profile-common
            modules.nixos.profile-development-docker
            modules.nixos.profile-desktop-mango
            modules.nixos.homeManager

            modules.nixos.plasma
            modules.nixos.sshd
            modules.nixos.zram-swap

            inputs.hardware.nixosModules.common-cpu-intel
            inputs.hardware.nixosModules.common-gpu-intel
            inputs.disko.nixosModules.disko
            ./zeus/zeus-disks.nix
            ./zeus/zeus-overrides.nix
            (inputs.secrets.nixosModules.zeus or { })
          ];

          networking.hostName = "zeus";
          system.stateVersion = "25.11";

          home-manager.users = {
            maroun = {
              imports = [
                modules.homeManager.profile-shell-maroun
                modules.homeManager.profile-desktop-mango
                modules.homeManager.sops
                (inputs.secrets.homeManagerModules.zeus-maroun or { })
              ];
              home.stateVersion = "25.11";
            };
            root = {
              imports = [
                modules.homeManager.profile-shell-root
                (inputs.secrets.homeManagerModules.zeus-root or { })
              ];
              home.stateVersion = "25.11";
            };
          };
        }
      ];
    };
}
