{ ... }:
{
  flake.modules.homeManager.swayosd = { config, pkgs, ... }: {
    services.swayosd.enable = true;

    systemd.user.services.swayosd-libinput-backend = {
      Unit = {
        Description = "SwayOSD libinput event backend";
        After = [
          config.wayland.systemd.target
          "swayosd.service"
        ];
        PartOf = [ config.wayland.systemd.target ];
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };

      Service = {
        ExecStart = "${config.services.swayosd.package}/bin/swayosd-libinput-backend";
        Restart = "on-failure";
      };

      Install.WantedBy = [ config.wayland.systemd.target ];
    };
  };
}
