{
  config,
  flakeModules,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom.duxshell;
  targets = config.custom.desktop.shellTargets.dms;
  cache = "${config.xdg.cacheHome}/wallust";
  staged = "${cache}/duxshell.generated.json";
  live = "${cache}/duxshell.json";
  roles = {
    primary = "color4";
    primaryText = "background";
    primaryContainer = "color0";
    secondary = "color5";
    surface = "background";
    surfaceText = "foreground";
    surfaceVariant = "color0";
    surfaceVariantText = "foreground";
    surfaceTint = "color4";
    background = "background";
    backgroundText = "foreground";
    outline = "color8";
    surfaceContainerLowest = "background";
    surfaceContainerLow = "background";
    surfaceContainer = "color0";
    surfaceContainerHigh = "color0";
    surfaceContainerHighest = "color8";
    error = "color1";
    warning = "color3";
    info = "color6";
  };
  palette = builtins.fromJSON (builtins.readFile ../wallust/colorschemes/nightfox.json);
  colors = palette.special // palette.colors;
  fallback = pkgs.writeText "duxshell-fallback.json" (
    builtins.toJSON (
      {
        name = "Nightfox";
      }
      // lib.mapAttrs (_: variable: colors.${variable}) roles
    )
  );

  publish = pkgs.writeShellApplication {
    name = "duxshell-wallust-publish";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.jq
      pkgs.util-linux
    ];
    text = ''
      cache=${lib.escapeShellArg cache}
      mkdir -p "$cache"
      exec 9>"$cache/duxshell-publish.lock"
      flock 9

      if [ -s ${lib.escapeShellArg staged} ]; then
        source=${lib.escapeShellArg staged}
      elif [ ! -s ${lib.escapeShellArg live} ]; then
        source=${fallback}
      else
        exit 0
      fi

      temporary="$(mktemp "$cache/.duxshell.XXXXXX")"
      trap 'rm -f "$temporary"' EXIT
      cp "$source" "$temporary"
      if ! jq -e --argjson keys ${lib.escapeShellArg (builtins.toJSON (builtins.attrNames roles))} '
        . as $theme | all($keys[];
          $theme[.] | type == "string" and test("^#[0-9a-fA-F]{6}$"))
      ' "$temporary" >/dev/null; then
        # A partial/invalid generation must not prevent the shell from starting.
        if [ -s ${lib.escapeShellArg live} ]; then
          exit 0
        fi
        cp ${fallback} "$temporary"
      fi
      mv -f "$temporary" ${lib.escapeShellArg live}
    '';
  };

  onWallpaper = pkgs.writeShellApplication {
    name = "duxshell-wallust";
    runtimeInputs = [
      config.custom.wallust.package
      pkgs.coreutils
      pkgs.util-linux
    ];
    text = ''
      wallpaper="''${1:-}"
      [[ -f "$wallpaper" ]] || exit 0
      mkdir -p ${lib.escapeShellArg cache}
      exec 9>${lib.escapeShellArg "${cache}/duxshell-generation.lock"}
      flock 9
      wallust run -- "$wallpaper"
    '';
  };
in
{
  imports = [ flakeModules.homeManager.wallust ];

  config = lib.mkIf (targets != [ ] && cfg.theming == "wallust") {
    custom.duxshell.settings = {
      currentThemeName = lib.mkDefault "custom";
      customThemeFile = lib.mkDefault live;
    };

    custom.wallust.settings.templates.duxshell = {
      template = "duxshell.json";
      target = staged;
    };
    xdg.configFile."wallust/templates/duxshell.json".text = builtins.toJSON (
      {
        name = "Wallust";
      }
      // lib.mapAttrs (_: variable: "{{${variable}}}") roles
    );

    programs.dank-material-shell.plugins.wallpaperWatcherDaemon = {
      src = "${inputs.duxshell}/quickshell/PLUGINS/WallpaperWatcherDaemon";
      settings.scriptPath = lib.getExe onWallpaper;
    };

    systemd.user.services.dms.Service.ExecStartPre = [ (lib.getExe publish) ];
    systemd.user.services.duxshell-wallust-publish = {
      Unit = {
        Description = "Publish the Wallust palette as a Dux custom theme";
        After = targets;
        PartOf = targets;
      };
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe publish;
      };
    };
    systemd.user.paths.duxshell-wallust = {
      Unit = {
        Description = "Watch completed Wallust theme writes";
        PartOf = targets;
      };
      Path = {
        PathChanged = staged;
        Unit = "duxshell-wallust-publish.service";
      };
      Install.WantedBy = targets;
    };
  };
}
