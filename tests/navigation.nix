# Evaluation-only regressions for the feature-first layout and editor schemas.
{ flake }:
let
  nova = flake.nixosConfigurations.nova;
  lib = nova.pkgs.lib;
  homes =
    host:
    host.pkgs.lib.modules.mapAttrsOfSubmodule (_: { opt, ... }: opt) host.options.home-manager.users;
  home =
    selected:
    (flake.lib.core.mkHomeOutput {
      system = "x86_64-linux";
      user = "check";
      modules = [ flake.modules.homeManager.profile-base ] ++ selected;
    }).config;
  xdgHome = home [ flake.modules.homeManager.xdg-desktop ];
  kdeHome = home [ flake.modules.homeManager.kdeconnect ];
  hyprlandHome = home [ flake.modules.homeManager.hyprland ];
  mangoSystem =
    (flake.lib.core.mkNixosOutput {
      system = "x86_64-linux";
      modules = [
        flake.modules.nixos.profile-desktop-mango
        { system.stateVersion = "26.11"; }
      ];
    }).config;
  versions = {
    ares = "24.11";
    nova = "26.11";
    vega = "24.11";
    zeus = "25.11";
  };
  development =
    name:
    (flake.lib.core.mkNixosOutput {
      system = "x86_64-linux";
      modules = [
        flake.modules.nixos.${name}
        {
          custom.primaryUser = "check";
          system.stateVersion = "26.11";
        }
      ];
    }).config;
  podman = development "profile-development";
  docker = development "profile-development-docker";
  extendedWrapper = flake.debug.extendModules {
    modules = [
      {
        flake.wrappers.mangowc = { lib, ... }: {
          package = lib.mkForce (
            nova.pkgs.mango.overrideAttrs (_: {
              pname = "navigation-wrapper-override";
            })
          );
        };
      }
    ];
  };
  checks = {
    searchableFeatureFiles = lib.all (path: builtins.pathExists (flake.outPath + "/${path}")) [
      "profiles/desktops/desktop-mango.nix"
      "profiles/desktops/desktop-hyprland.nix"
      "aspects/desktops/mango/mango.nix"
      "aspects/desktops/mango/mango-wrapper.nix"
      "aspects/desktops/mango/mango-nixos.nix"
      "aspects/desktops/mango/mango-home.nix"
      "aspects/desktops/mango/mango-bindings.nix"
      "aspects/desktops/hyprland/hyprland-bindings.nix"
      "aspects/desktops/hyprland/hyprland.nix"
      "aspects/desktops/hyprland/hyprland-app-bindings.nix"
      "aspects/shell/mvim.nix"
      "outputs/ares.nix"
      "outputs/lyra.nix"
      "outputs/nova.nix"
      "outputs/vega.nix"
      "outputs/zeus.nix"
      "outputs/nova/nova-maroun-overrides.nix"
    ];
    noHostCompositionNodes =
      lib.all (name: !(builtins.hasAttr name flake.modules.nixos)) [
        "ares" "nova" "vega" "zeus"
      ]
      && !(flake.modules.darwin ? lyra)
      && lib.all (name: !(builtins.hasAttr name flake.modules.homeManager)) [
        "ares-maroun" "ares-root" "nova-maroun" "nova-root"
        "vega-maroun" "vega-root" "zeus-maroun" "zeus-root" "lyra-mdeeb"
      ];
    inlineOutputComposition = lib.all (
      name:
      let
        source = builtins.readFile (flake.outPath + "/outputs/${name}.nix");
        users = if name == "lyra" then [ "mdeeb" ] else [ "maroun" "root" ];
      in
      lib.hasInfix "home-manager.users" source
      && lib.hasInfix "./${name}/${name}-overrides.nix" source
      && lib.all (user: lib.hasInfix "homeManagerModules.${name}-${user}" source) users
      && !(builtins.pathExists (flake.outPath + "/outputs/${name}/${name}-home.nix"))
      && !(builtins.pathExists (flake.outPath + "/outputs/${name}/${name}-settings.nix"))
      && !(builtins.pathExists (flake.outPath + "/outputs/${name}/${name}.nix"))
    ) [ "ares" "lyra" "nova" "vega" "zeus" ];
    settingsOnlyOverrides = lib.all (
      path:
      let source = builtins.readFile (flake.outPath + "/outputs/${path}");
      in !(lib.hasInfix "imports =" source)
        && !(lib.hasInfix "stateVersion" source)
        && !(lib.hasInfix "networking.hostName" source)
        && !(lib.hasInfix "home-manager.users" source)
    ) [
      "ares/ares-overrides.nix"
      "lyra/lyra-overrides.nix"
      "nova/nova-overrides.nix"
      "nova/nova-maroun-overrides.nix"
      "vega/vega-overrides.nix"
      "zeus/zeus-overrides.nix"
    ];
    systemProfileDoesNotSelectHome =
      !(mangoSystem ? home-manager) && mangoSystem.custom.desktop.sessions.mango.name == "mango";
    bareHyprlandDoesNotSelectApps =
      lib.hasInfix ''hl.bind("SUPER + Q",'' hyprlandHome.wayland.windowManager.hyprland.extraConfig
      && !(lib.hasInfix ''hl.bind("SUPER + A",'' hyprlandHome.wayland.windowManager.hyprland.extraConfig);
    xdgStillIncludesKdeConnect =
      xdgHome.services.kdeconnect.enable
      && xdgHome.services.kdeconnect.indicator
      && lib.hasInfix "dbus-launch" (
        lib.concatStringsSep "\n" xdgHome.systemd.user.services.kdeconnect.Service.ExecStart
      )
      && xdgHome.xdg.mimeApps.defaultApplications."text/html" == [ "firefox.desktop" ];
    kdeConnectIndependentlySelectable =
      kdeHome.services.kdeconnect.enable && !kdeHome.xdg.mimeApps.enable;
    developmentVariants =
      podman.virtualisation.podman.enable
      && !podman.virtualisation.docker.enable
      && docker.virtualisation.docker.enable
      && !docker.virtualisation.podman.enable
      && podman.virtualisation.libvirtd.enable
      && docker.virtualisation.libvirtd.enable;
    sharedDevelopmentToolchain =
      lib.all
        (
          package:
          builtins.elem (toString package) (map toString podman.environment.systemPackages)
          && builtins.elem (toString package) (map toString docker.environment.systemPackages)
        )
        (
          with nova.pkgs;
          [
            gcc
            python3
            distrobox
            flake.inputs.fenix.packages.x86_64-linux.minimal.toolchain
          ]
        );
    embeddedUserSchemas = lib.all (
      host:
      let
        users = homes host;
      in
      users.maroun ? custom.duxshell.layout
      && !(users.root ? custom.duxshell.layout)
      && users.maroun.home.username.value == "maroun"
      && users.root.home.username.value == "root"
    ) (builtins.attrValues flake.nixosConfigurations);
    actualNovaHomeValue = (homes nova).maroun.custom.duxshell.layout.value == "island";
    wrapperExtensionsPreserved =
      extendedWrapper.config.flake.nixosConfigurations.nova.config.custom.desktop.mango.package.drvPath
      != nova.config.custom.desktop.mango.package.drvPath;
    darwinUserSchema = (homes flake.darwinConfigurations.lyra).mdeeb.programs.aerospace.enable.value;
    hostVersionsPreserved = lib.all (
      name:
      let
        config = flake.nixosConfigurations.${name}.config;
      in
      config.system.stateVersion == versions.${name}
      && config.home-manager.users.maroun.home.stateVersion == versions.${name}
      && config.home-manager.users.root.home.stateVersion == versions.${name}
    ) (builtins.attrNames versions);
  };
  failed = builtins.attrNames (lib.filterAttrs (_: passed: !passed) checks);
in
assert lib.assertMsg (failed == [ ]) "Navigation regressions: ${lib.concatStringsSep ", " failed}";
checks
