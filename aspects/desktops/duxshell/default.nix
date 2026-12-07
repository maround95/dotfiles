{ lib, config, ... }:
let
  modules = config.flake.modules;
in
{
  perSystem = { pkgs, channels, ... }: {
    packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      dux-shell = channels.unstable-small.dux-shell;
    };
  };

  flake.modules.nixos.duxshell = { lib, ... }: {
    security.polkit.enable = true;
    security.pam.services.dankshell = { };
    services.upower.enable = lib.mkDefault true;
  };

  flake.modules.homeManager.duxshell = {
    imports = [
      modules.homeManager.wallust
      ./duxshell-home.nix
      ./duxshell-wallust.nix
    ];
  };
}
