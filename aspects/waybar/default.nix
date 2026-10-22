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
      targets = config.custom.desktop.shellTargets.waybar;
    in
    {
      options.custom.waybar.configuration = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Waybar configuration selected by the active desktop integration.";
      };

      config = lib.mkIf (targets != [ ]) {
        programs.waybar = {
          enable = true;
          systemd = {
            enable = true;
            inherit targets;
          };
        };

        # Home Manager also enables Waybar through tray.target by default,
        # which would start it in Dux sessions too.
        systemd.user.services.waybar = {
          Unit.PartOf = lib.mkForce targets;
          Install.WantedBy = lib.mkForce targets;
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
