{ ... }:
{
  flake.modules.homeManager.rofi = { pkgs, ... }: {
    home.packages = with pkgs; [ rofi gojq ];
    xdg.configFile."rofi/config.rasi".source = ./config.rasi;
  };
}
