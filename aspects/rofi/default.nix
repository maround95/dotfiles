{ ... }:
{
  flake.modules.homeManager.rofi =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    lib.mkIf (config.custom.desktop.shellTargets.waybar != [ ]) {
      home.packages = with pkgs; [
        rofi
        gojq
      ];
      xdg.configFile."rofi/config.rasi".source = ./config.rasi;
    };
}
