{ cfg }:
{
  currentThemeName = "purple";
  barConfigs = [
    (
      {
        id = "default";
        name = "Main";
        enabled = true;
        position = 0;
        screenPreferences = [ "all" ];
        showOnLastDisplay = true;
        island = cfg.layout == "island";
        leftWidgets = [
          "launcherButton"
          "workspaceSwitcher"
        ];
        centerWidgets = [
          "music"
          "clock"
        ];
        rightWidgets = [
          "systemTray"
          "notificationButton"
          "battery"
          "controlCenterButton"
        ];
      }
      // (
        if cfg.layout == "island" then
          {
            islandFloating = cfg.island.floating;
            islandPlacement = "edge";
            islandReserveThickness = 44;
            islandCompactThickness = 38;
            islandOuterGap = 4;
            islandInteractionMode = cfg.island.interactionMode;
            islandSatellitesEnabled = cfg.island.satellites;
            islandSystemOsd = false;
          }
        else
          { }
      )
    )
  ];
  frameEnabled = cfg.layout == "frame";
}
