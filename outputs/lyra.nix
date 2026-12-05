{ config, inputs, lib, ... }:
let
  modules = config.flake.modules;
in
{
  flake.darwinConfigurations.lyra =
    assert lib.assertMsg (
      !(modules.darwin ? lyra)
      && !(modules.homeManager ? lyra-mdeeb)
    ) ''
      Lyra composition is inline in outputs/lyra.nix.
      Migrate private host/user contributions to secrets.darwinModules.lyra and
      secrets.homeManagerModules.lyra-mdeeb; share public composition through profiles.
    '';
    config.flake.lib.core.mkDarwinOutput {
      system = "aarch64-darwin";
      modules = [
        {
          imports = [
            modules.darwin.homeManager
            modules.darwin.kanata
            modules.darwin.sops
            ./lyra/lyra-overrides.nix
            (inputs.secrets.darwinModules.lyra or { })
          ];

          networking.hostName = "lyra";
          system.stateVersion = 6;

          home-manager.users.mdeeb = {
            imports = [
              modules.homeManager.profile-shell-maroun
              modules.homeManager.profile-desktop-darwin
              modules.homeManager.misc-tools
              modules.homeManager.sops
              (inputs.secrets.homeManagerModules.lyra-mdeeb or { })
            ];
            home.stateVersion = "26.11";
          };
        }
      ];
    };
}
