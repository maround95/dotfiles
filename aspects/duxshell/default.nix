{ lib, config, inputs, ... }:
let
  flakeModules = config.flake.modules;
in
{
  perSystem = { pkgs, channels, ... }: {
    packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      dux-shell = channels.unstable-small.dux-shell;
    };
  };

  flake.modules.nixos.duxshell =
    {
      config,
      lib,
      ...
    }:
    {
      imports = [
        flakeModules.nixos.desktop-shell
        flakeModules.nixos.desktop-default-session
      ];

      config =
        lib.mkIf
          (lib.any (name: (config.custom.desktop.shells.${name} or "waybar") == "dms") (
            builtins.attrNames config.custom.desktop.sessions
          ))
          {
            security.polkit.enable = true;
            security.pam.services.dankshell = { };
            services.upower.enable = lib.mkDefault true;
          };
    };

  flake.modules.homeManager.duxshell =
    {
      config,
      lib,
      pkgs,
      channels,
      ...
    }:
    let
      cfg = config.custom.duxshell;
      targets = config.custom.desktop.shellTargets.dms;
      package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.dux-shell;
      json = pkgs.formats.json { };
      settings = lib.recursiveUpdate (import ./settings.nix { inherit cfg; }) cfg.settings;
      settingsFile = "${config.xdg.configHome}/dms/settings.json";
    in
    {
      imports = [
        flakeModules.homeManager.desktop-shell
        inputs.duxshell.homeModules.default
        ./wallust.nix
      ];

      options.custom.duxshell = {
        layout = lib.mkOption {
          type = lib.types.enum [
            "bar"
            "island"
            "frame"
          ];
          default = "bar";
        };
        island = {
          floating = lib.mkOption {
            type = lib.types.bool;
            default = false;
          };
          interactionMode = lib.mkOption {
            type = lib.types.enum [
              "click"
              "hybrid"
            ];
            default = "hybrid";
          };
          satellites = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
        };
        theming = lib.mkOption {
          type = lib.types.enum [
            "wallust"
            "static"
          ];
          default = "wallust";
          description = "Shell palette source; Matugen is disabled in both modes.";
        };
        settingsMode = lib.mkOption {
          type = lib.types.enum [
            "declarative"
            "seeded"
          ];
          default = "declarative";
          description = "Manage settings with Nix, or seed a writable file only when absent.";
        };
        settings = lib.mkOption {
          type = json.type;
          default = { };
          description = "Dux settings overriding the aspect's layout and theme defaults.";
        };
      };

      config = lib.mkIf (targets != [ ]) {
        assertions = [
          {
            assertion = config.programs.dank-material-shell.package.outPath == package.outPath;
            message = "Dux must use the flake's canonical unstable-small package.";
          }
        ];

        programs.dank-material-shell = {
          enable = true;
          inherit package;
          quickshell.package = channels.unstable-small.quickshell;
          systemd = {
            enable = true;
            target = builtins.head targets;
          };
          enableDynamicTheming = false;
          enableCalendarEvents = false;
          enableAudioWavelength = false;
          settings = lib.mkIf (cfg.settingsMode == "declarative") settings;
        };

        systemd.user.services.dms = {
          Unit = {
            After = lib.mkForce targets;
            PartOf = lib.mkForce targets;
            ConditionEnvironment = "WAYLAND_DISPLAY";
          };
          Install.WantedBy = lib.mkForce targets;
          Service.Environment = [
            "DMS_DISABLE_MATUGEN=1"
            "TERMINAL=kitty"
          ];
        };

        home.activation.seedDuxSettings = lib.mkIf (cfg.settingsMode == "seeded") (
          lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            if [ -L ${lib.escapeShellArg settingsFile} ]; then
              echo "Refusing to seed Dux settings over a symlink: ${settingsFile}" >&2
              exit 1
            fi
            if [ ! -e ${lib.escapeShellArg settingsFile} ]; then
              run ${pkgs.coreutils}/bin/install -Dm600 \
                ${json.generate "dms-settings.json" settings} ${lib.escapeShellArg settingsFile}
            fi
          ''
        );
      };
    };
}
