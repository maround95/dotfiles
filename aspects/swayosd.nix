{ ... }:
{
  flake.modules.homeManager.swayosd =
    { config, lib, ... }:
    let
      targets = config.custom.desktop.shellTargets.waybar;
    in
    lib.mkIf (targets != [ ]) {
      services.swayosd.enable = true;

      systemd.user.services.swayosd = {
        Unit.After = lib.mkForce targets;
        Unit.PartOf = lib.mkForce targets;
        Install.WantedBy = lib.mkForce targets;
      };

      systemd.user.services.swayosd-libinput-backend = {
        Unit = {
          Description = "SwayOSD libinput event backend";
          After = targets ++ [ "swayosd.service" ];
          PartOf = targets;
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };

        Service = {
          ExecStart = "${config.services.swayosd.package}/bin/swayosd-libinput-backend";
          Restart = "on-failure";
        };

        Install.WantedBy = targets;
      };
    };
}
