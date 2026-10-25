{ config, inputs, ... }:
let
  flakeConfig = config;
  flakeModules = config.flake.modules;
  mkMango =
    { pkgs, backend }:
    flakeConfig.flake.wrappers.mangowc.wrap {
      inherit pkgs;
      imports = [ ./mango-bindings.nix ];
      desktopShell = {
        inherit backend;
        package =
          if backend == "dms" then
            inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.dux-shell
          else
            null;
      };
    };
in
{
  imports = [ inputs.nix-wrapper-modules.flakeModules.wrappers ];

  flake.wrappers.mangowc =
    {
      wlib,
      pkgs,
      lib,
      ...
    }:
    let
      mango = pkgs.mango.overrideAttrs (_: {
        version = "0.18.2";
        src = pkgs.fetchFromGitHub {
          owner = "mangowm";
          repo = "mango";
          tag = "0.18.2";
          hash = "sha256-n/VaBi0yVOggB+ERQFCRNzYEfYpDSqbYkG066WCendQ=";
        };
      });
    in
    {
      imports = [ wlib.wrapperModules.mangowc ];

      package = mango;

      drv.postInstall = lib.mkAfter ''
        desktop="$out/share/wayland-sessions/mango.desktop"
        rm -f "$desktop"
        substitute "${mango}/share/wayland-sessions/mango.desktop" "$desktop" \
          --replace-fail 'Exec=mango' "Exec=$out/bin/mango"
      '';
    };

  flake.modules.nixos.mango =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      mango = mkMango {
        inherit pkgs;
        backend = config.custom.desktop.shells.mango;
      };
    in
    {
      imports = [
        flakeModules.nixos.desktop-shell
        flakeModules.nixos.desktop-default-session
      ];
      options.custom.desktop.mango.package = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = "Mango wrapper used by the system login session.";
      };
      config = {
        custom.desktop.mango.package = mango;
        environment.systemPackages = [ mango ];
        custom.desktop.sessions.mango = {
          name = "mango";
          cmd = "${mango}/bin/mango";
        };
      };
    };

  flake.modules.homeManager.mango-apps =
    {
      config,
      lib,
      osConfig ? null,
      pkgs,
      ...
    }:
    let
      systemMango = if osConfig == null then null else osConfig.custom.desktop.mango.package or null;
      mango =
        if systemMango != null then
          systemMango
        else
          mkMango {
            inherit pkgs;
            backend = config.custom.desktop.shells.mango;
          };
    in
    {
      imports = [ flakeModules.homeManager.desktop-shell ];
      assertions = [
        {
          assertion =
            systemMango == null || config.custom.desktop.shells.mango == osConfig.custom.desktop.shells.mango;
          message = "Home Manager's Mango shell provider must match the system Mango wrapper.";
        }
      ];
      home.packages = [ mango ];
      custom.desktop.sessionTargets.mango = "mango-session.target";
      systemd.user.targets.mango-session.Unit = {
        Description = "Mango compositor session";
        BindsTo = [ "graphical-session.target" ];
        Wants = [ "graphical-session-pre.target" ];
        After = [ "graphical-session-pre.target" ];
      };
    };

  perSystem =
    { pkgs, ... }:
    {
      wrappers.packages.mangowc = !pkgs.stdenv.hostPlatform.isLinux;
    };
}
