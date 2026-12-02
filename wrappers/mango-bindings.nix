{
  config,
  lib,
  pkgs,
  ...
}:
let
  dux = config.desktopShell.backend == "dms";
  ipc = "${lib.getExe config.desktopShell.package} ipc call";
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
  options.desktopShell = {
    backend = lib.mkOption {
      type = lib.types.enum [
        "waybar"
        "dms"
      ];
      default = "waybar";
    };
    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      description = "Dux Shell package used by Mango's DMS bindings.";
    };
  };

  config.passthru = {
    desktopShell = config.desktopShell.backend;
    desktopBindings = {
      inherit (config.settings) bind binds bindl;
    };
  };

  config.sourcedFiles = [
    "~/.config/mango/monitors-local.conf"
  ];

  config.settings = {
    trackpad_natural_scrolling = 1;

    # 1 permits requested/per-window tearing; 2 forces it for all fullscreen apps.
    allow_tearing = 1;
    window_rule = [
      "app_id:^steam_app_1778820$,title:^TEKKEN™8[[:space:]]*$,force_tearing:1,vrr_only_fullscreen:1"
    ];

    # Three-finger swipes leave two-finger scrolling untouched.
    gesturebind = [
      "NONE,left,3,viewtoright"
      "NONE,right,3,viewtoleft"
      "NONE,up,3,spawn,${if dux then "${ipc} launcher toggle" else "${lib.getExe pkgs.wofi} -S drun"}"
      "NONE,down,3,toggle_special_tag"
    ];

    bind = [
      "SUPER,Q,killclient"
      "SUPER,Return,spawn,${lib.getExe pkgs.kitty}"
      "SUPER,F,spawn,${lib.getExe pkgs.firefox}"
      "SUPER,S,toggle_special_tag"
      "SUPER+SHIFT,S,tag_special_tag"
      "ALT,Return,togglefullscreen"
      "SUPER,E,spawn,${lib.getExe pkgs.nautilus}"
      # P is exclusively screenshots.
      "SUPER,P,spawn,${lib.getExe screenshot} copy"
      "SUPER+SHIFT,P,spawn,${lib.getExe screenshot} save"
      "NONE,Print,spawn,${lib.getExe screenshot} copy"
      "SHIFT,Print,spawn,${lib.getExe screenshot} save"
    ]
    ++ (
      if dux then
        [
          "SUPER,A,spawn,${ipc} launcher toggle"
          "SUPER,V,spawn,${ipc} clipboard toggle"
          "SUPER,N,spawn,${ipc} notifications dismiss"
          "SUPER+SHIFT,N,spawn,${ipc} notifications dismissAllPopups"
          "SUPER,M,spawn,${ipc} notifications toggle"
          "SUPER,Escape,spawn,${ipc} powermenu toggle"
          "SUPER+CTRL,L,spawn,${ipc} lock lock"
        ]
      else
        [
          "SUPER,A,spawn,${lib.getExe pkgs.wofi} -S drun"
          "SUPER,N,spawn,${pkgs.dunst}/bin/dunstctl close"
          "SUPER+SHIFT,N,spawn,${pkgs.dunst}/bin/dunstctl close"
          "SUPER,M,spawn,${pkgs.dunst}/bin/dunstctl history-pop"
          "SUPER,V,spawn,${lib.getExe clipboard}"
          "SUPER,Escape,spawn,${lib.getExe pkgs.wlogout}"
        ]
    )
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
    bindl =
      if dux then
        [
          "NONE,XF86AudioMute,spawn,${ipc} audio mute"
          "NONE,XF86AudioMicMute,spawn,${ipc} mic mute"
          "NONE,XF86AudioRaiseVolume,spawn,${ipc} audio increment 5"
          "NONE,XF86AudioLowerVolume,spawn,${ipc} audio decrement 5"
          "NONE,XF86MonBrightnessUp,spawn,${ipc} brightness increment 10 \"\""
          "NONE,XF86MonBrightnessDown,spawn,${ipc} brightness decrement 10 \"\""
        ]
      else
        [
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
