{
  lib,
  pkgs,
  config,
  ...
}:
let
  cachePath = "${config.xdg.cacheHome}/wallust";
  dux = config.custom.desktop.shells.hyprland == "dms";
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

  ''
  + import ./hyprland-app-bindings.nix { inherit config lib; };
}
