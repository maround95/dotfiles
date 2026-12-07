{ lib, pkgs, config, ... }:
let
  cfg = config.custom.wallust;
  cachePath = "${config.xdg.cacheHome}/wallust";
  colorschemeDir = ./colorschemes;
  templates = {
    kitty = {
      template = "kitty.conf";
      target = "${config.xdg.configHome}/kitty/colors.conf";
    };
    neopywal = {
      template = "colors.vim";
      target = "${config.xdg.cacheHome}/wal/colors-wal.vim";
    };
    zellij = {
      template = "zellij.kdl";
      target = "${config.xdg.configHome}/zellij/themes/wallust.kdl";
    };
    palette = {
      template = "palette.json";
      target = "${cachePath}/palette.json";
    };
  };
in
{
  options.custom.wallust = {
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.wallust;
    };
    settings = lib.mkOption {
      type = (pkgs.formats.toml { }).type;
      default = { };
      description = "Effective wallust.toml settings.";
    };
  };
  config = {
    home.packages = [ cfg.package ];
    custom.wallust.settings = {
      backend = lib.mkDefault "wal";
      alpha = lib.mkDefault 90;
      threshold = lib.mkDefault 1;
      palette = lib.mkDefault "dark";
      check_contrast = lib.mkDefault true;
      templates = lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) templates;
    };
    xdg.configFile = {
      "wallust/wallust.toml".source = (pkgs.formats.toml { }).generate "wallust.toml" cfg.settings;
      "wallust/templates/palette.json".text = builtins.toJSON {
        special = lib.genAttrs [ "background" "foreground" "cursor" ] (name: "{{${name}}}");
        colors = lib.genAttrs (map (n: "color${toString n}") (lib.range 0 15)) (name: "{{${name}}}");
      };
      "wallust/templates/kitty.conf".text = ''
        foreground {{foreground}}
        background {{background}}
        background_opacity {{ alpha / 100 }}
        cursor {{cursor}}
        active_tab_foreground {{background}}
        active_tab_background {{foreground}}
        inactive_tab_foreground {{foreground}}
        inactive_tab_background {{background}}
        active_border_color {{foreground}}
        inactive_border_color {{background}}
        bell_border_color {{color1}}
      '' + lib.concatMapStrings (n: "color${toString n} {{color${toString n}}}\n") (lib.range 0 15);
      "wallust/templates/colors.vim".text = ''
        let background = "{{background}}"
        let foreground = "{{foreground}}"
        let cursor = "{{cursor}}"
      '' + lib.concatMapStrings (n: ''let color${toString n} = "{{color${toString n}}}"'' + "\n") (lib.range 0 15);
      "wallust/templates/zellij.kdl".text = ''
        themes {
          wallust {
            fg "{{foreground}}"
            bg "{{background}}"
            black "{{background}}"
            red "{{color1}}"
            green "{{color2}}"
            yellow "{{color3}}"
            orange "{{color11}}"
            blue "{{color4}}"
            magenta "{{color5}}"
            cyan "{{color6}}"
            white "{{color15}}"
          }
        }
      '';
    } // lib.genAttrs
      (map (name: "wallust/colorschemes/${name}") (builtins.attrNames (builtins.readDir colorschemeDir)))
      (path: { source = colorschemeDir + "/${baseNameOf path}"; });
    home.activation.ensureWallustColorscheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      if [ -s "${cachePath}/palette.json" ]; then
        run ${lib.getExe cfg.package} --skip-sequences cs "${cachePath}/palette.json"
      elif [ ! -s "${config.xdg.configHome}/kitty/colors.conf" ] && [ ! -s "${cachePath}/sequences" ]; then
        run ${lib.getExe cfg.package} cs ${config.custom.theme.colorscheme}
      fi
    '';
    programs.kitty.extraConfig = "include colors.conf";
  };
}
