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

  flake.modules.nixos.duxshell = { config, lib, ... }: {
    imports = [ modules.nixos.desktop-shell modules.nixos.desktop-default-session ];

    config = lib.mkIf
      (lib.any (name: (config.custom.desktop.shells.${name} or "waybar") == "dms") (
        builtins.attrNames config.custom.desktop.sessions
      ))
      {
        security.polkit.enable = true;
        security.pam.services.dankshell = { };
        services.upower.enable = lib.mkDefault true;
      };
  };

  flake.modules.homeManager.duxshell = {
    imports = [
      modules.homeManager.desktop-shell
      modules.homeManager.wallust
      ./duxshell-home.nix
      ./duxshell-wallust.nix
    ];
  };
}
