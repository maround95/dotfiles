{
  lib,
  pkgs,
  config,
  ...
}:
let
  cachePath = "${config.xdg.cacheHome}/wallust";
  dux = config.custom.desktop.shells.hyprland == "dms";
  ipc = "${lib.getExe config.programs.dank-material-shell.package} ipc call";
  exec = command: "hl.dsp.exec_cmd(${builtins.toJSON command})";
in
{
  home.packages = [
    (pkgs.grimblast.override { hyprland = config.wayland.windowManager.hyprland.package; })
  ]
  ++ lib.optional (!dux) pkgs.wofi;

  custom.desktop.logoutCommand = "hyprctl dispatch 'hl.dsp.exit()'";
  custom.desktop.sessionTargets.hyprland = "hyprland-session.target";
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

  custom.wallust.settings.templates.hyprland = {
    template = "hyprland.lua";
    target = "${cachePath}/hyprland.lua";
  };

  xdg.configFile."wallust/templates/hyprland.lua".text = ''
    hl.config({
      general = {
        col = { inactive_border = "rgb({{color11 | strip}})" },
      },
    })
  '';

  home.activation.ensureHyprlandWallustColors =
    lib.hm.dag.entryAfter [ "ensureWallustColorscheme" ]
      ''
        if [ ! -f "${cachePath}/hyprland.lua" ]; then
          run ${lib.getExe config.custom.wallust.package} cs ${lib.escapeShellArg config.custom.theme.colorscheme}
        fi
      '';

  wayland.windowManager.hyprland.extraConfig = ''
    require(${builtins.toJSON "${cachePath}/hyprland.lua"})

    hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus"))
    hl.bind("SUPER + P", hl.dsp.exec_cmd("grimblast copy area"))
    hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("grimblast save area"))
    hl.bind("Print", hl.dsp.exec_cmd("grimblast copy area"))
    hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grimblast save area"))
  ''
  + (
    if dux then
      ''
        hl.bind("SUPER + A", ${exec "${ipc} launcher toggle"})
        hl.bind("SUPER + V", ${exec "${ipc} clipboard toggle"})
        hl.bind("SUPER + N", ${exec "${ipc} notifications dismiss"})
        hl.bind("SUPER + SHIFT + N", ${exec "${ipc} notifications dismissAllPopups"})
        hl.bind("SUPER + M", ${exec "${ipc} notifications toggle"})
        hl.bind("SUPER + Escape", ${exec "${ipc} powermenu toggle"})
        hl.bind("SUPER + CTRL + L", ${exec "${ipc} lock lock"})
        hl.bind("XF86AudioMute", ${exec "${ipc} audio mute"}, { locked = true })
        hl.bind("XF86AudioMicMute", ${exec "${ipc} mic mute"}, { locked = true })
        hl.bind("XF86AudioRaiseVolume", ${exec "${ipc} audio increment 5"}, { locked = true, repeating = true })
        hl.bind("XF86AudioLowerVolume", ${exec "${ipc} audio decrement 5"}, { locked = true, repeating = true })
        hl.bind("XF86MonBrightnessUp", ${exec "${ipc} brightness increment 10 \"\""}, { locked = true, repeating = true })
        hl.bind("XF86MonBrightnessDown", ${exec "${ipc} brightness decrement 10 \"\""}, { locked = true, repeating = true })
      ''
    else
      ''
        hl.bind("SUPER + A", hl.dsp.exec_cmd("wofi -S drun"))
        hl.bind("SUPER + V", hl.dsp.exec_cmd("cliphist list | rofi -dmenu | cliphist decode | wl-copy"))
        hl.bind("SUPER + N", hl.dsp.exec_cmd("dunstctl close"))
        hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd("dunstctl close-all"))
        hl.bind("SUPER + M", hl.dsp.exec_cmd("dunstctl history-pop"))
        hl.bind("SUPER + Escape", hl.dsp.exec_cmd("wlogout"))
        hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true })
        hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"), { locked = true })
        hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise --max-volume 150"), { locked = true, repeating = true })
        hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower --max-volume 150"), { locked = true, repeating = true })
        hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness +10"), { locked = true, repeating = true })
        hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness -10"), { locked = true, repeating = true })
      ''
  );
}
