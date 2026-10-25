# Evaluation only: no derivations are built and no desktop services are run.
{ flake }:
let
  nova = flake.nixosConfigurations.nova;
  lib = nova.pkgs.lib;
  system = nova.config;
  home = system.home-manager.users.maroun;
  mango = system.custom.desktop.mango.package;
  duxPackage = flake.packages.x86_64-linux.dux-shell;
  small = flake.allSystems.x86_64-linux._module.args.channels.unstable-small;
  variant = module: (nova.extendModules { modules = [ module ]; }).config;
  allDms = variant (
    { lib, ... }: {
      custom.desktop.shells.hyprland = lib.mkForce "dms";
    }
  );
  allDmsHome = allDms.home-manager.users.maroun;
  staticHome =
    (variant (
      { lib, ... }: {
        home-manager.users.maroun.custom.duxshell.theming = lib.mkForce "static";
      }
    )).home-manager.users.maroun;
  seededHome =
    (variant {
      home-manager.users.maroun.custom.duxshell.settingsMode = "seeded";
    }).home-manager.users.maroun;
  mismatchHome =
    (variant {
      home-manager.users.maroun.custom.desktop.shells.mango = "waybar";
    }).home-manager.users.maroun;
  failures = config: map (a: a.message) (builtins.filter (a: !a.assertion) config.assertions);
  only = targets: service: service.Install.WantedBy == targets && service.Unit.PartOf == targets;
  bindings = lib.splitString "\n" home.wayland.windowManager.hyprland.extraConfig;
  hyprlandBinds = key: builtins.filter (lib.hasInfix ''hl.bind("${key}",'');
  matching = pattern: builtins.filter (b: builtins.match pattern b != null);
  waybarServices = [
    "waybar"
    "dunst"
    "awww-daemon"
    "swayosd"
    "swayosd-libinput-backend"
    "cliphist-text-watcher"
    "cliphist-image-watcher"
  ];
  templates = h: h.xdg.configFile."wallust/wallust.toml".source.drvAttrs.value.templates;
  layout =
    mode:
    import ../aspects/duxshell/settings.nix {
      cfg = home.custom.duxshell // {
        layout = mode;
      };
    };
  standalone =
    (flake.lib.core.mkHomeOutput {
      name = "check-mango";
      system = "x86_64-linux";
      user = "check";
      platform = "linux";
      modules = [
        flake.modules.homeManager.platform-linux
        flake.modules.homeManager.profile-base
        flake.modules.homeManager.profile-desktop-mango
        { custom.desktop.shells.mango = "dms"; }
      ];
    }).config;
  wsl =
    (flake.lib.core.mkHomeOutput {
      name = "check-wsl";
      system = "x86_64-linux";
      user = "check";
      platform = "wsl";
      modules = [
        flake.modules.homeManager.platform-wsl
        flake.modules.homeManager.profile-base
        flake.modules.homeManager.profile-wsl
      ];
    }).config;
  checks = {
    packageProvenance =
      duxPackage.drvPath == small.dux-shell.drvPath
      && home.programs.dank-material-shell.package.drvPath == duxPackage.drvPath
      && allDmsHome.programs.dank-material-shell.package.drvPath == duxPackage.drvPath
      && standalone.programs.dank-material-shell.package.drvPath == duxPackage.drvPath
      && home.programs.dank-material-shell.quickshell.package.drvPath == small.quickshell.drvPath
      &&
        matching "SUPER,A,.*" mango.desktopBindings.bind == [
          "SUPER,A,spawn,${lib.getExe duxPackage} ipc call launcher toggle"
        ];
    novaProviders =
      system.custom.desktop.shells == {
        mango = "dms";
        hyprland = "waybar";
      }
      && home.custom.desktop.shells == system.custom.desktop.shells;
    dmsSession =
      only [ "mango-session.target" ] home.systemd.user.services.dms
      && !(system.systemd.user.services ? dms)
      && home.systemd.user.services.dms.Service.Type == "notify"
      && builtins.elem "QS_DISABLE_CRASH_HANDLER=1" home.systemd.user.services.dms.Service.Environment;
    waybarSessions = lib.all (
      name: only [ "hyprland-session.target" ] home.systemd.user.services.${name}
    ) waybarServices;
    noDunstActivation =
      !(home.xdg.dataFile ? "dbus-1/services/org.knopwob.dunst.service")
      && lib.any (p: p.name or "" == "dunst-session") home.home.packages;
    hyprlandBindings =
      builtins.length (hyprlandBinds "SUPER + Q" bindings) == 1
      && lib.hasInfix "hl.dsp.window.close()" (builtins.head (hyprlandBinds "SUPER + Q" bindings))
      && hyprlandBinds "SUPER + D" bindings == [ ]
      && builtins.length (hyprlandBinds "SUPER + A" bindings) == 1
      && lib.hasInfix "wofi -S drun" (builtins.head (hyprlandBinds "SUPER + A" bindings))
      && hyprlandBinds "SUPER + CTRL + P" bindings == [ ];
    mangoBindings =
      matching "SUPER,Q,.*" mango.desktopBindings.bind == [ "SUPER,Q,killclient" ]
      && matching "SUPER,D,.*" mango.desktopBindings.bind == [ ]
      && builtins.length (matching "SUPER,A,.*launcher toggle" mango.desktopBindings.bind) == 1
      &&
        matching ".*(rofi|wofi|dunst|cliphist|swayosd).*" (
          mango.desktopBindings.bind ++ mango.desktopBindings.bindl
        ) == [ ];
    mangoWrapper =
      mango.desktopShell == "dms"
      && system.custom.desktop.sessions.mango.cmd == "${mango}/bin/mango"
      && lib.any (p: toString p == toString mango) home.home.packages
      && home.systemd.user.targets ? mango-session
      && builtins.elem "Home Manager's Mango shell provider must match the system Mango wrapper." (
        failures mismatchHome
      );
    maintainedSettings =
      home.xdg.configFile ? "dms/settings.json"
      && !(home.xdg.configFile ? "DankMaterialShell/settings.json")
      && !(home.programs.dank-material-shell.settings ? dankIslandBarId)
      && (builtins.head home.programs.dank-material-shell.settings.barConfigs).island;
    layouts =
      !(builtins.head (layout "bar").barConfigs).island
      && !(layout "bar").frameEnabled
      && (builtins.head (layout "island").barConfigs).island
      && !(layout "island").frameEnabled
      && (layout "frame").frameEnabled
      && !(builtins.head (layout "frame").barConfigs).island;
    wallust =
      home.programs.dank-material-shell.settings.currentThemeName == "custom"
      && (templates home) ? duxshell
      && (templates home) ? waybar
      && (templates home).duxshell.target != home.programs.dank-material-shell.settings.customThemeFile
      && home.systemd.user.paths.duxshell-wallust.Install.WantedBy == [ "mango-session.target" ]
      && home.programs.dank-material-shell.plugins.wallpaperWatcherDaemon.enable;
    matugenDisabled =
      !home.programs.dank-material-shell.enableDynamicTheming
      && builtins.elem "DMS_DISABLE_MATUGEN=1" home.systemd.user.services.dms.Service.Environment;
    staticTheme =
      staticHome.programs.dank-material-shell.settings.currentThemeName == "purple"
      && !(staticHome.systemd.user.paths ? duxshell-wallust)
      && staticHome.programs.dank-material-shell.plugins == { };
    seededSettings =
      seededHome.programs.dank-material-shell.settings == { }
      && !(seededHome.xdg.configFile ? "dms/settings.json")
      && seededHome.home.activation ? seedDuxSettings;
    hyprlandSwitch =
      only [ "hyprland-session.target" "mango-session.target" ] allDmsHome.systemd.user.services.dms
      && lib.all (name: !(builtins.hasAttr name allDmsHome.systemd.user.services)) waybarServices
      &&
        builtins.length (
          builtins.filter (lib.hasInfix "launcher toggle") (
            hyprlandBinds "SUPER + A" (
              lib.splitString "\n" allDmsHome.wayland.windowManager.hyprland.extraConfig
            )
          )
        ) == 1
      && !((templates allDmsHome) ? waybar)
      && !((templates allDmsHome) ? dunst)
      && !((templates allDmsHome) ? rofi)
      && !((templates allDmsHome) ? wlogout);
    standaloneMango =
      standalone.custom.desktop.shellTargets.dms == [ "mango-session.target" ]
      && standalone.programs.dank-material-shell.enable
      && failures standalone == [ ];
    unaffectedHost =
      !(flake.nixosConfigurations.ares.config.home-manager.users.maroun.systemd.user.services ? dms);
    nonDesktopIsolation =
      !(flake.packages.aarch64-darwin ? dux-shell)
      && !(wsl.programs ? dank-material-shell)
      && failures wsl == [ ]
      && !(
        flake.darwinConfigurations.lyra.config.home-manager.users.mdeeb.programs ? dank-material-shell
      );
    assertions =
      failures system == [ ]
      && failures home == [ ]
      && failures allDms == [ ]
      && failures allDmsHome == [ ];
  };
  failed = builtins.attrNames (lib.filterAttrs (_: passed: !passed) checks);
in
assert lib.assertMsg (
  failed == [ ]
) "Desktop shell evaluations failed: ${lib.concatStringsSep ", " failed}";
checks
