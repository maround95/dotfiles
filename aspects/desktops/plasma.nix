{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.plasma = {
    imports = [ nixos.desktop-default-session ];

    services.desktopManager.plasma6.enable = true;

    custom.desktop.sessions.plasma = {
      name = "plasma";
      cmd = "startplasma-wayland";
    };
  };
}
