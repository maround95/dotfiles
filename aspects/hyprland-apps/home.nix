{
  lib,
  pkgs,
  config,
  ...
}:
let
  cachePath = "${config.home.homeDirectory}/.cache/wallust";
in
{
  imports = [
    ({ lib, ... }: {
      wayland.windowManager.hyprland.settings.bind = lib.mkBefore [
        "$mod, D, exec, rofi -show drun -replace -i"
        "$mod, P, exec, ${lib.getExe config.custom.desktop.projectPicker}"
      ];
    })
    ({ lib, ... }: {
      wayland.windowManager.hyprland.settings.bind = lib.mkAfter [
        "$mod, V, exec, cliphist list | rofi -dmenu | cliphist decode | wl-copy"
        "$mod, E, exec, nautilus"
        "$mod, P, exec, grimblast copy area"
        "$mod SHIFT, P, exec, grimblast save area"
        ", Print, exec, grimblast copy area"
        "SHIFT, Print, exec, grimblast save area"
      ];
    })
  ];

  custom.desktop.logoutCommand = "hyprctl dispatch exit";
  custom.waybar.configuration = ../waybar/config/hyprland.jsonc;

  xdg.portal = {
    enable = true;
    config = {
      common.default = [ "kde" ];
      kde.default = [ "kde" ];
      hyprland.default = [
        "hyprland"
        "gtk"
      ];
    };
    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
      xdg-desktop-portal-gtk
    ];
  };

  wayland.windowManager.hyprland.settings = {
    bindl = [
      ", XF86AudioMute, exec, swayosd-client --output-volume mute-toggle"
      ", XF86AudioMicMute, exec, swayosd-client --input-volume mute-toggle"
    ];

    bindel = [
      ", XF86AudioRaiseVolume, exec, swayosd-client --output-volume raise --max-volume 150"
      ", XF86AudioLowerVolume, exec, swayosd-client --output-volume lower --max-volume 150"
      ", XF86MonBrightnessUp, exec, swayosd-client --brightness +10"
      ", XF86MonBrightnessDown, exec, swayosd-client --brightness -10"
    ];
  };

  custom.wallust.settings.templates.hyprland = {
    template = "hyprland.conf";
    target = "${cachePath}/hyprland.conf";
  };

  xdg.configFile."wallust/templates/hyprland.conf".text = ''
    $background = rgb({{background | strip}})
    $foreground = rgb({{foreground | strip}})
    $color0 = rgb({{color0 | strip}})
    $color1 = rgb({{color1 | strip}})
    $color2 = rgb({{color2 | strip}})
    $color3 = rgb({{color3 | strip}})
    $color4 = rgb({{color4 | strip}})
    $color5 = rgb({{color5 | strip}})
    $color6 = rgb({{color6 | strip}})
    $color7 = rgb({{color7 | strip}})
    $color8 = rgb({{color8 | strip}})
    $color9 = rgb({{color9 | strip}})
    $color10 = rgb({{color10 | strip}})
    $color11 = rgb({{color11 | strip}})
    $color12 = rgb({{color12 | strip}})
    $color13 = rgb({{color13 | strip}})
    $color14 = rgb({{color14 | strip}})
    $color15 = rgb({{color15 | strip}})

    general {
      col.inactive_border = $color11
    }
  '';

  wayland.windowManager.hyprland.extraConfig = ''
    source=${cachePath}/hyprland.conf
  '';
}
