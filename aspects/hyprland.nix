{ ... }:
{
  flake.modules.nixos.hyprland =
    { inputs, pkgs, ... }:
    let
      hyprlandPkgs = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      programs.hyprland = {
        enable = true;
        package = hyprlandPkgs.hyprland;
        portalPackage = hyprlandPkgs.xdg-desktop-portal-hyprland;
        xwayland.enable = true;
      };

      custom.desktop.sessions.hyprland = {
        name = "hyprland";
        cmd = "start-hyprland";
      };
    };

  flake.modules.homeManager.hyprland =
    {
      inputs,
      lib,
      pkgs,
      config,
      osConfig ? null,
      ...
    }:
    let
      monitorsConfPath = "${config.xdg.configHome}/hyprland-monitors.lua";
      package =
        if osConfig != null && osConfig ? programs && osConfig.programs ? hyprland then
          osConfig.programs.hyprland.package
        else
          inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;

      portalPackage =
        if osConfig != null && osConfig ? programs && osConfig.programs ? hyprland then
          osConfig.programs.hyprland.portalPackage
        else
          inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    in
    {
      imports = [ inputs.hyprland.homeManagerModules.default ];

      home.packages = with pkgs; [
        brightnessctl
        grim
        hypridle
        hyprpicker
        pavucontrol
        playerctl
        slurp
        gsettings-desktop-schemas
        material-icons
        corefonts
        wofi
        wf-recorder
        wl-clipboard
        wl-gammactl
      ];

      home.activation.ensureHyprlandMonitorsConfFile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${pkgs.python3}/bin/python3 - <<'PY'
        import json
        import math
        import os
        from pathlib import Path
        import tempfile

        target = Path(${builtins.toJSON monitorsConfPath})
        old = target.with_suffix(".conf")
        if target.exists() or target.is_symlink():
            raise SystemExit(0)

        monitors = []
        if old.exists():
            for number, line in enumerate(old.read_text().splitlines(), 1):
                line = line.split("#", 1)[0].strip()
                if not line:
                    continue
                key, separator, value = line.partition("=")
                fields = [field.strip() for field in value.split(",")]
                error = f"Please convert {old}:{number} to {target} manually; unsupported monitor configuration"
                if key.strip() != "monitor" or not separator or len(fields) != 4 or any("$" in field for field in fields):
                    raise SystemExit(error)
                output, mode, position, scale = fields
                if not mode or not position:
                    raise SystemExit(error)
                if scale != "auto":
                    try:
                        scale = float(scale)
                    except ValueError:
                        raise SystemExit(error)
                    if not math.isfinite(scale) or scale <= 0:
                        raise SystemExit(error)
                quote = lambda value: json.dumps(value, ensure_ascii=False)
                monitors.append(f"hl.monitor({{ output = {quote(output)}, mode = {quote(mode)}, position = {quote(position)}, scale = {quote(scale)} }})")
        if not monitors:
            monitors.append('hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })')

        target.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(mode="w", dir=target.parent, delete=False) as temporary:
            temporary.write("\n".join(monitors) + "\n")
        try:
            # Publish only a complete file, without replacing an existing Lua config.
            os.link(temporary.name, target)
        finally:
            os.unlink(temporary.name)
        PY
      '';

      wayland.windowManager.hyprland = {
        enable = true;
        inherit package portalPackage;

        xwayland.enable = true;
        systemd = {
          enable = true;
          variables = [ "--all" ];
        };
        configType = "lua";

        settings = {
          config = {
            general = {
              gaps_out = 10;
            };

            input = {
              kb_layout = "us,ara,de";
              kb_options = "grp:win_space_toggle";
              touchpad.natural_scroll = true;
            };

            binds.movefocus_cycles_fullscreen = true;

            xwayland.force_zero_scaling = true;

            cursor.inactive_timeout = 5;

            decoration = {
              rounding = 2;
              inactive_opacity = 0.90;

              blur = {
                enabled = true;
                size = 10;
                passes = 4;
                ignore_opacity = true;
                popups = true;
                new_optimizations = true;
              };
            };

            misc = {
              disable_hyprland_logo = true;
              disable_splash_rendering = true;
            };
          };

          window_rule = [
            {
              name = "anydesk-float";
              match = {
                class = "^(Anydesk)$";
                title = "^(anydesk)$";
              };
              float = true;
            }
            {
              name = "idea-opacity";
              match.class = "^(jetbrains-idea-ce)$";
              opacity = "1.0 override";
            }
            {
              name = "jetbrains-no-initial-focus";
              match = {
                class = "(jetbrains-)(.*)";
                float = false;
              };
              no_initial_focus = true;
            }
            {
              name = "jetbrains-center";
              match = {
                class = "(jetbrains-)(.*)";
                initial_title = "(.+)";
                float = false;
              };
              center = true;
            }
            {
              name = "jetbrains-empty-center";
              match = {
                class = "(jetbrains-)(.*)";
                title = "^$";
                initial_title = "^$";
                float = false;
              };
              center = true;
            }
          ];

          animation = {
            leaf = "specialWorkspace";
            enabled = true;
            speed = 1.5;
            bezier = "default";
            style = "fade";
          };
        };

        extraConfig = ''
          require(${builtins.toJSON monitorsConfPath})

          hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
          hl.bind("SUPER + A", hl.dsp.exec_cmd("wofi -S drun"))
          hl.bind("SUPER + F", hl.dsp.exec_cmd("firefox"))
          hl.bind("SUPER + Q", hl.dsp.window.close())

          hl.bind("SUPER + N", hl.dsp.exec_cmd("dunstctl close"))
          hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd("dunstctl close-all"))
          hl.bind("SUPER + M", hl.dsp.exec_cmd("dunstctl history-pop"))

          hl.bind("SUPER + S", hl.dsp.workspace.toggle_special())
          hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special" }))

          for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
            hl.bind("SUPER + " .. key, hl.dsp.focus({ direction = direction }))
            hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
          end

          for i = 1, 9 do
            hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
            hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
          end

          hl.bind("ALT + Return", hl.dsp.window.fullscreen())
          hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
          hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

          hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
          hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"))
          hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
          hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
        '';
      };
    };
}
