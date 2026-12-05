{
  config,
  osConfig ? null,
  ...
}:
let
  systemMango = if osConfig == null then null else osConfig.custom.desktop.mango.package or null;
in
{
  assertions = [
    {
      assertion =
        systemMango == null || config.custom.desktop.shells.mango == osConfig.custom.desktop.shells.mango;
      message = "Home Manager's Mango shell provider must match the system Mango wrapper.";
    }
  ];
  custom.desktop.sessionTargets.mango = "mango-session.target";
  systemd.user.targets.mango-session.Unit = {
    Description = "Mango compositor session";
    BindsTo = [ "graphical-session.target" ];
    Wants = [ "graphical-session-pre.target" ];
    After = [ "graphical-session-pre.target" ];
  };
}
