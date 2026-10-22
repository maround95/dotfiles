{
  lib,
  pkgs,
  config,
  ...
}:
let
  cachePath = "${config.home.homeDirectory}/.cache/wallust";
  openProjectScript = pkgs.writeShellApplication {
    name = "select-project";
    runtimeInputs = with pkgs; [
      zoxide
      rofi
      kitty
    ];
    text = ''
      dir=$(zoxide query --list | rofi -dmenu -i -matching fuzzy) || exit 0
      if [[ -n "$dir" ]]; then
        kitty --title="Project: $dir" --directory="$dir"
      fi
    '';
  };
in
{
  home.packages = [
    (pkgs.grimblast.override { hyprland = config.wayland.windowManager.hyprland.package; })
  ];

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

    hl.bind("SUPER + D", hl.dsp.exec_cmd("rofi -show drun -replace -i"))
    hl.bind("SUPER + CTRL + P", hl.dsp.exec_cmd("${lib.getExe openProjectScript}"))
    hl.bind("SUPER + V", hl.dsp.exec_cmd("cliphist list | rofi -dmenu | cliphist decode | wl-copy"))
    hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus"))
    hl.bind("SUPER + P", hl.dsp.exec_cmd("grimblast copy area"))
    hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("grimblast save area"))
    hl.bind("Print", hl.dsp.exec_cmd("grimblast copy area"))
    hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grimblast save area"))

    hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true })
    hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"), { locked = true })
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise --max-volume 150"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower --max-volume 150"), { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness +10"), { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness -10"), { locked = true, repeating = true })
  '';
}
