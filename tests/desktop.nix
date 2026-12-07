# Evaluation-only regressions for the concrete Mango + Dux desktop.
{ flake }:
let
  nova = flake.nixosConfigurations.nova;
  lib = nova.pkgs.lib;
  system = nova.config;
  home = system.home-manager.users.maroun;
  mango = system.wrappers.mangowc.wrapper;
  dux = flake.packages.x86_64-linux.dux-shell;
  failures = c: map (a: a.message) (builtins.filter (a: !a.assertion) c.assertions);
  variant = module: (nova.extendModules { modules = [ module ]; }).config.home-manager.users.maroun;
  # Overrides are applied at the actual embedded user's scope.
  staticHome = variant ({ lib, ... }: {
    home-manager.users.maroun.custom.duxshell.theming = lib.mkForce "static";
  });
  seeded = variant { home-manager.users.maroun.custom.duxshell.settingsMode = "seeded"; };
  overrideHome = variant {
    home-manager.users.maroun.custom.wallust.settings = {
      alpha = 75;
      templates.kitty.target = "/tmp/kitty-wallust-override.conf";
    };
  };
  standalone = (flake.lib.core.mkHomeOutput {
    system = "x86_64-linux"; user = "check";
    modules = [
      flake.modules.homeManager.profile-base
      flake.modules.homeManager.profile-desktop-mango
      flake.modules.homeManager.xdg-portals
      ({ config, ... }: {
        xdg.portal.configPackages = [ config.wrappers.mangowc.wrapper ];
      })
    ];
  }).config;
  embeddedHome = userPortals: (flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [
      flake.modules.nixos.homeManager
      {
        system.stateVersion = "26.11";
        # Required by HM portal discovery with useUserPackages.
        environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];
        home-manager.users.check.imports = [
          flake.modules.homeManager.profile-base
          flake.modules.homeManager.mango-apps
        ] ++ lib.optional userPortals ({ config, ... }: {
          imports = [ flake.modules.homeManager.xdg-portals ];
          xdg.portal.configPackages = [ config.wrappers.mangowc.wrapper ];
        });
      }
    ];
  }).config;
  embeddedUserPortals = embeddedHome true;
  embeddedNoPortals = embeddedHome false;
  isolated = (flake.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ flake.modules.nixos.profile-desktop-mango { system.stateVersion = "26.11"; } ];
  }).config;
  layout = mode: import ../aspects/desktops/duxshell/duxshell-settings.nix {
    cfg = home.custom.duxshell // { layout = mode; };
  };
  retiredServices = [ "waybar" "dunst" "awww-daemon" "swayosd"
    "swayosd-libinput-backend" "cliphist-text-watcher" "cliphist-image-watcher" ];
  templates = h: h.custom.wallust.settings.templates;
  checks = {
    allHostsMigrated = lib.all (host:
      let c = host.config; h = c.home-manager.users.maroun;
      in c.custom.desktop.preferred == "mango"
        && !(c.custom.desktop.sessions ? hyprland)
        && c.services.greetd.enable
        && c.services.avahi.enable
        && c.programs.kdeconnect.enable
        && c.services.playerctld.enable
        && h.programs.dank-material-shell.enable
        && !(h.custom.desktop or { } ? shells)
        && lib.all (n: !(builtins.hasAttr n h.systemd.user.services)) retiredServices
        && failures c == [ ] && failures h == [ ]
    ) (builtins.attrValues flake.nixosConfigurations);
    packageProvenance =
      dux.drvPath == flake.allSystems.x86_64-linux._module.args.channels.unstable-small.dux-shell.drvPath
      && home.programs.dank-material-shell.package.drvPath == dux.drvPath
      && standalone.programs.dank-material-shell.package.drvPath == dux.drvPath;
    sessionWiring =
      home.systemd.user.services.dms.Install.WantedBy == [ "mango-session.target" ]
      && home.systemd.user.services.dms.Unit.PartOf == [ "mango-session.target" ]
      && builtins.elem mango home.systemd.user.packages
      && builtins.elem mango system.systemd.packages
      && system.custom.desktop.sessions.mango.cmd == "${mango}/bin/mango"
      && lib.any (p: p == mango) system.services.displayManager.sessionPackages;
    isolatedSystemComplete =
      isolated.xdg.portal.enable
      && isolated.xdg.portal.wlr.enable
      && !(isolated.xdg.portal.config ? mango)
      && builtins.elem isolated.wrappers.mangowc.wrapper isolated.xdg.portal.configPackages
      && !(isolated.environment.etc ? "xdg/xdg-desktop-portal/mango-portals.conf")
      && isolated.programs.dconf.enable && isolated.programs.xwayland.enable
      && isolated.security.polkit.enable
      && isolated.security.pam.services ? dankshell
      && !(isolated ? home-manager);
    standaloneComplete =
      standalone.programs.dank-material-shell.enable
      && standalone.xdg.portal.enable
      && standalone.xdg.portal.config == { }
      && builtins.elem standalone.wrappers.mangowc.wrapper standalone.xdg.portal.configPackages
      && home.xdg.portal.configPackages == [ ]
      && standalone.systemd.user.packages != [ ]
      && failures standalone == [ ];
    explicitPortalOwnership =
      !home.xdg.portal.enable
      && !embeddedNoPortals.xdg.portal.enable
      && !embeddedNoPortals.home-manager.users.check.xdg.portal.enable
      && embeddedNoPortals.home-manager.users.check.xdg.portal.configPackages == [ ]
      && !embeddedUserPortals.xdg.portal.enable
      && embeddedUserPortals.home-manager.users.check.xdg.portal.enable
      && builtins.elem
        embeddedUserPortals.home-manager.users.check.wrappers.mangowc.wrapper
        embeddedUserPortals.home-manager.users.check.xdg.portal.configPackages
      && failures embeddedUserPortals.home-manager.users.check == [ ];
    bindings =
      builtins.elem "SUPER,Q,killclient" mango.desktopBindings.bind
      && builtins.elem "SUPER,A,spawn,${lib.getExe dux} ipc call launcher toggle" mango.desktopBindings.bind
      && lib.all (b: !(lib.hasInfix "hyprctl" b || lib.hasInfix "swayosd" b || lib.hasInfix "wofi" b))
        (mango.desktopBindings.bind ++ mango.desktopBindings.bindl);
    settings =
      home.xdg.configFile ? "dms/settings.json"
      && !(home.xdg.configFile ? "DankMaterialShell/settings.json")
      && (builtins.head home.programs.dank-material-shell.settings.barConfigs).island;
    layouts =
      !(builtins.head (layout "bar").barConfigs).island
      && !(layout "bar").frameEnabled
      && (builtins.head (layout "island").barConfigs).island
      && (layout "frame").frameEnabled;
    wallust =
      (templates home) ? duxshell
      && home.programs.dank-material-shell.plugins.wallpaperWatcherDaemon.enable
      && home.systemd.user.paths.duxshell-wallust.Install.WantedBy == [ "mango-session.target" ]
      && lib.all (name: !(builtins.hasAttr name (templates home))) [ "waybar" "hyprland" "dunst" "rofi" "wlogout" ];
    wallustOverrides =
      overrideHome.custom.wallust.settings.alpha == 75
      && overrideHome.custom.wallust.settings.templates.kitty.target == "/tmp/kitty-wallust-override.conf"
      && lib.all (n: builtins.hasAttr n (templates overrideHome)) [ "kitty" "neopywal" "zellij" "palette" "duxshell" ]
      && overrideHome.custom.wallust.settings == overrideHome.xdg.configFile."wallust/wallust.toml".source.drvAttrs.value;
    staticTheme =
      staticHome.programs.dank-material-shell.settings.currentThemeName == "purple"
      && !(staticHome.systemd.user.paths ? duxshell-wallust);
    seededSettings = seeded.programs.dank-material-shell.settings == { }
      && !(seeded.xdg.configFile ? "dms/settings.json")
      && seeded.home.activation ? seedDuxSettings;
    nonDesktopIsolation =
      !(flake.packages.aarch64-darwin ? dux-shell)
      && !(flake.darwinConfigurations.lyra.config.home-manager.users.mdeeb.programs ? dank-material-shell)
      && !(system.home-manager.users.root.programs ? dank-material-shell);
  };
  failed = builtins.attrNames (lib.filterAttrs (_: ok: !ok) checks);
in
assert lib.assertMsg (failed == [ ]) "Desktop regressions: ${lib.concatStringsSep ", " failed}";
checks
