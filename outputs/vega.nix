{ config, inputs, lib, ... }:
let
  modules = config.flake.modules;
in
{
  flake.nixosConfigurations.vega =
    assert lib.assertMsg (
      !(modules.nixos ? vega)
      && !(modules.homeManager ? vega-maroun)
      && !(modules.homeManager ? vega-root)
    ) ''
      Vega composition is inline in outputs/vega.nix.
      Migrate private host/user contributions to secrets.nixosModules.vega and
      secrets.homeManagerModules.vega-<user>; share public composition through profiles.
    '';
    config.flake.lib.core.mkNixosOutput {
      system = "x86_64-linux";
      modules = [
        {
          imports = [
            modules.nixos.profile-common
            modules.nixos.profile-development
            modules.nixos.profile-desktop-hyprland
            modules.nixos.homeManager

            modules.nixos.plasma
            modules.nixos.sshd

            inputs.hardware.nixosModules.common-cpu-amd
            inputs.hardware.nixosModules.common-cpu-amd-pstate
            inputs.hardware.nixosModules.common-cpu-amd-zenpower
            inputs.hardware.nixosModules.common-gpu-amd
            inputs.hardware.nixosModules.common-gpu-nvidia-nonprime
            inputs.disko.nixosModules.disko
            ./vega/vega-disks.nix
            ./vega/vega-overrides.nix
            (inputs.secrets.nixosModules.vega or { })
          ];

          networking.hostName = "vega";
          system.stateVersion = "24.11";

          home-manager.users = {
            maroun = {
              imports = [
                modules.homeManager.profile-shell-maroun
                modules.homeManager.profile-desktop-hyprland
                (inputs.secrets.homeManagerModules.vega-maroun or { })
              ];
              home.stateVersion = "24.11";
            };
            root = {
              imports = [
                modules.homeManager.profile-shell-root
                (inputs.secrets.homeManagerModules.vega-root or { })
              ];
              home.stateVersion = "24.11";
            };
          };
        }
      ];
    };
}
