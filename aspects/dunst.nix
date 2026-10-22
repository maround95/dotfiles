{ ... }:
{
  flake.modules.homeManager.dunst =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      targets = config.custom.desktop.shellTargets.waybar;
      # Keep Dunst available without exposing its D-Bus auto-activation file
      # in sessions whose notification server is Dux.
      dunst = pkgs.symlinkJoin {
        name = "dunst-session";
        paths = [ pkgs.dunst ];
        postBuild = ''
          rm "$out/share/dbus-1/services/org.knopwob.dunst.service"
        '';
      };
    in
    lib.mkIf (targets != [ ]) {
      home.packages = [ dunst ];

      systemd.user.services.dunst = {
        Unit = {
          Description = "Dunst notification daemon";
          After = targets;
          PartOf = targets;
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };

        Service = {
          Type = "dbus";
          BusName = "org.freedesktop.Notifications";
          ExecStart = lib.escapeShellArgs [ "${pkgs.dunst}/bin/dunst" ];
        };
        Install.WantedBy = targets;
      };
    };
}
