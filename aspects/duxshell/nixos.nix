{
  config,
  flakeModules,
  lib,
  ...
}:
{
  imports = [ flakeModules.nixos.desktop-shell ];

  config =
    lib.mkIf
      (lib.any (name: (config.custom.desktop.shells.${name} or "waybar") == "dms") (
        builtins.attrNames config.custom.desktop.sessions
      ))
      {
        security.polkit.enable = true;
        security.pam.services.dankshell = { };
        services.upower.enable = lib.mkDefault true;
      };
}
