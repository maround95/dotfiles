{ ... }:
{
  flake.modules.homeManager.waybar =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      configuration = config.custom.waybar.configuration;
    in
    {
      options.custom.waybar.configuration = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Waybar configuration selected by the active desktop integration.";
      };

      config = {
        programs.waybar = {
          enable = true;
          systemd = {
            enable = true;
            targets = [ config.wayland.systemd.target ];
          };
        };

        xdg.configFile."waybar" = lib.mkIf (configuration != null) {
          source = pkgs.runCommand "waybar-config" { } ''
            mkdir -p "$out"
            cp -r ${./config}/. "$out"/
            cp ${configuration} "$out/config"
          '';
          recursive = true;
        };
      };
    };
}
