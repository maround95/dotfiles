{ config, lib, pkgs, ... }:
let
  ipc = "${lib.getExe config.duxPackage} ipc call";
  swipe = pkgs.writeShellApplication {
    name = "mango-swipe";
    runtimeInputs = [ config.package pkgs.jq ];
    text = ''
      action="$(mmsg get all-monitors | jq -er --arg action "$1" '
        .monitors[] | select(.active) |
        if .active_tags == [0] then "leaveoverview"
        elif .special_active then "toggle_special_tag"
        else $action end
      ')"
      mmsg dispatch "$action"
    '';
  };
  screenshot = pkgs.writeShellApplication {
    name = "mango-screenshot";
    runtimeInputs = with pkgs; [ grim slurp wl-clipboard xdg-user-dirs coreutils ];
    text = ''
      geometry="$(slurp)"
      if [[ "''${1:-copy}" == save ]]; then
        directory="$(xdg-user-dir PICTURES)/Screenshots"
        mkdir -p "$directory"
        grim -g "$geometry" "$directory/$(date +%Y-%m-%d_%H-%M-%S-%N).png"
      else
        grim -g "$geometry" - | wl-copy --type image/png
      fi
    '';
  };
in
{
  # A concrete dependency, not a selectable shell-provider interface.
  options.duxPackage = lib.mkOption { type = lib.types.package; };
  config.passthru.desktopBindings = {
    inherit (config.settings) bind binds bindl;
  };
  config.sourcedFiles = [ "~/.config/mango/monitors-local.conf" ];
  config.settings = {
    xkb_rules_layout = "us,ara,de";
    xkb_rules_options = "grp:win_space_toggle";
    trackpad_natural_scrolling = 1;
    allow_tearing = 1;
    window_rule = [
      "app_id:^steam_app_1778820$,title:^TEKKEN™8[[:space:]]*$,force_tearing:1,vrr_only_fullscreen:1"
      "app_id:^(Anydesk)$,title:^(anydesk)$,is_floating:1"
      "app_id:^(jetbrains-idea-ce)$,focused_opacity:1.0,unfocused_opacity:1.0"
      "app_id:^(jetbrains-).*,is_floating:0,no_focus:1"
    ];
    gesturebind = [
      "NONE,left,3,viewtoright"
      "NONE,right,3,viewtoleft"
      "NONE,up,3,spawn,${lib.getExe swipe} toggleoverview"
      "NONE,down,3,spawn,${lib.getExe swipe} toggle_special_tag"
    ];
    bind = [
      "SUPER,Q,killclient"
      "SUPER,Return,spawn,${lib.getExe pkgs.kitty}"
      "SUPER,F,spawn,${lib.getExe pkgs.firefox}"
      "SUPER,S,toggle_special_tag"
      "SUPER+SHIFT,S,tag_special_tag"
      "ALT,Return,togglefullscreen"
      "SUPER,E,spawn,${lib.getExe pkgs.nautilus}"
      "SUPER,P,spawn,${lib.getExe screenshot} copy"
      "SUPER+SHIFT,P,spawn,${lib.getExe screenshot} save"
      "NONE,Print,spawn,${lib.getExe screenshot} copy"
      "SHIFT,Print,spawn,${lib.getExe screenshot} save"
      "SUPER,A,spawn,${ipc} launcher toggle"
      "SUPER,V,spawn,${ipc} clipboard toggle"
      "SUPER,N,spawn,${ipc} notifications dismiss"
      "SUPER+SHIFT,N,spawn,${ipc} notifications dismissAllPopups"
      "SUPER,M,spawn,${ipc} notifications toggle"
      "SUPER,Escape,spawn,${ipc} powermenu toggle"
      "SUPER+CTRL,L,spawn,${ipc} lock lock"
    ]
    ++ lib.concatMap (direction: [
      "SUPER,${direction.key},focusdir,${direction.name}"
      "SUPER+SHIFT,${direction.key},move_client,${direction.name}"
    ]) [
      { key = "H"; name = "left"; }
      { key = "J"; name = "down"; }
      { key = "K"; name = "up"; }
      { key = "L"; name = "right"; }
    ]
    ++ lib.concatMap (tag: [
      "SUPER,${toString tag},view,${toString tag}"
      "SUPER+SHIFT,${toString tag},tag,${toString tag}"
    ]) (lib.range 1 9);
    binds = [
      "NONE,XF86AudioPlay,spawn,${lib.getExe pkgs.playerctl} play-pause"
      "NONE,XF86AudioPause,spawn,${lib.getExe pkgs.playerctl} pause"
      "NONE,XF86AudioNext,spawn,${lib.getExe pkgs.playerctl} next"
      "NONE,XF86AudioPrev,spawn,${lib.getExe pkgs.playerctl} previous"
    ];
    bindl = [
      "NONE,XF86AudioMute,spawn,${ipc} audio mute"
      "NONE,XF86AudioMicMute,spawn,${ipc} mic mute"
      "NONE,XF86AudioRaiseVolume,spawn,${ipc} audio increment 5"
      "NONE,XF86AudioLowerVolume,spawn,${ipc} audio decrement 5"
      "NONE,XF86MonBrightnessUp,spawn,${ipc} brightness increment 10 \"\""
      "NONE,XF86MonBrightnessDown,spawn,${ipc} brightness decrement 10 \"\""
    ];
    mousebind = [
      "SUPER,btn_left,moveresize,curmove"
      "SUPER,btn_right,moveresize,curresize"
    ];
  };
}
