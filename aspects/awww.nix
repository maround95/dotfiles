{ ... }:
{
  flake.modules.homeManager.awww =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      targets = config.custom.desktop.shellTargets.waybar;
    in
    lib.mkIf (targets != [ ]) {
      home.packages = [ pkgs.awww ];

      systemd.user.services.awww-daemon = {
        Unit = {
          Description = "awww wallpaper daemon";
          After = targets;
          PartOf = targets;
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };

        Service = {
          Type = "exec";
          ExecStart = "${pkgs.awww}/bin/awww-daemon";
          Restart = "on-failure";
        };

        Install.WantedBy = targets;
      };
    };
}
