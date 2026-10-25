{ ... }:
{
  flake.modules.nixos.plasma = { flakeModules, ... }: {
    imports = [ flakeModules.nixos.desktop-default-session ];

    services.desktopManager.plasma6.enable = true;

    custom.desktop.sessions.plasma = {
      name = "plasma";
      cmd = "startplasma-wayland";
    };
  };
}
