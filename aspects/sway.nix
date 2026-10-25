{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.sway = {
    imports = [ nixos.desktop-default-session ];

    programs.sway.enable = true;

    custom.desktop.sessions.sway = {
      name = "sway";
      cmd = "sway";
    };
  };
}
