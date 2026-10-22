{ lib, pkgs, ... }:
let
  screenshot = pkgs.writeShellApplication {
    name = "mango-screenshot";
    runtimeInputs = with pkgs; [
      grim
      slurp
      wl-clipboard
      xdg-user-dirs
      coreutils
    ];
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
  clipboard = pkgs.writeShellApplication {
    name = "mango-clipboard";
    runtimeInputs = with pkgs; [
      cliphist
      rofi
      wl-clipboard
    ];
    text = ''
      cliphist list | rofi -dmenu | cliphist decode | wl-copy
    '';
  };
in
{
  settings = {
    trackpad_natural_scrolling = 1;

    bind = [
      "SUPER,Q,killclient"
      "SUPER,D,spawn,${lib.getExe pkgs.rofi} -show drun -replace -i"
      "SUPER,Return,spawn,${lib.getExe pkgs.kitty}"
      "SUPER,A,spawn,${lib.getExe pkgs.wofi} -S drun"
      "SUPER,F,spawn,${lib.getExe pkgs.firefox}"
      "SUPER,N,spawn,${pkgs.dunst}/bin/dunstctl close"
      "SUPER+SHIFT,N,spawn,${pkgs.dunst}/bin/dunstctl close"
      "SUPER,M,spawn,${pkgs.dunst}/bin/dunstctl history-pop"
      "SUPER,S,toggle_special_tag"
      "SUPER+SHIFT,S,tag_special_tag"
      "ALT,Return,togglefullscreen"
      "SUPER,V,spawn,${lib.getExe clipboard}"
      "SUPER,E,spawn,${lib.getExe pkgs.nautilus}"
      # P is exclusively screenshots.
      "SUPER,P,spawn,${lib.getExe screenshot} copy"
      "SUPER+SHIFT,P,spawn,${lib.getExe screenshot} save"
      "NONE,Print,spawn,${lib.getExe screenshot} copy"
      "SHIFT,Print,spawn,${lib.getExe screenshot} save"
    ]
    ++
      lib.concatMap
        (direction: [
          "SUPER,${direction.key},focusdir,${direction.name}"
          "SUPER+SHIFT,${direction.key},move_client,${direction.name}"
        ])
        [
          {
            key = "H";
            name = "left";
          }
          {
            key = "J";
            name = "down";
          }
          {
            key = "K";
            name = "up";
          }
          {
            key = "L";
            name = "right";
          }
        ]
    ++ lib.concatMap (tag: [
      "SUPER,${toString tag},view,${toString tag}"
      "SUPER+SHIFT,${toString tag},tag,${toString tag}"
    ]) (lib.range 1 9);

    # Match media keysyms: Play and Pause can resolve to the same keycode.
    # XF86AudioPlayPause from Hyprland is not an XKB keysym; Play handles play/pause.
    binds = [
      "NONE,XF86AudioPlay,spawn,${lib.getExe pkgs.playerctl} play-pause"
      "NONE,XF86AudioPause,spawn,${lib.getExe pkgs.playerctl} pause"
      "NONE,XF86AudioNext,spawn,${lib.getExe pkgs.playerctl} next"
      "NONE,XF86AudioPrev,spawn,${lib.getExe pkgs.playerctl} previous"
    ];

    # Mango repeats held bindings without Hyprland's `e` flag.
    bindl = [
      "NONE,XF86AudioMute,spawn,${pkgs.swayosd}/bin/swayosd-client --output-volume mute-toggle"
      "NONE,XF86AudioMicMute,spawn,${pkgs.swayosd}/bin/swayosd-client --input-volume mute-toggle"
      "NONE,XF86AudioRaiseVolume,spawn,${pkgs.swayosd}/bin/swayosd-client --output-volume raise --max-volume 150"
      "NONE,XF86AudioLowerVolume,spawn,${pkgs.swayosd}/bin/swayosd-client --output-volume lower --max-volume 150"
      "NONE,XF86MonBrightnessUp,spawn,${pkgs.swayosd}/bin/swayosd-client --brightness +10"
      "NONE,XF86MonBrightnessDown,spawn,${pkgs.swayosd}/bin/swayosd-client --brightness -10"
    ];
    mousebind = [
      "SUPER,btn_left,moveresize,curmove"
      "SUPER,btn_right,moveresize,curresize"
    ];
  };
}
