{ ... }:
{
  flake.modules.nixos.sway = { flakeModules, ... }: {
    imports = [ flakeModules.nixos.desktop-default-session ];

    programs.sway.enable = true;

    custom.desktop.sessions.sway = {
      name = "sway";
      cmd = "sway";
    };
  };
}
