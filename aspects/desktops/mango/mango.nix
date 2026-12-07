{ config, inputs, ... }:
let
  modules = config.flake.modules;
  mango = config.flake.wrappers.mangowc;
in
{
  imports = [ inputs.nix-wrapper-modules.flakeModules.wrappers ];

  flake.wrappers.mangowc = { pkgs, ... }: {
    imports = [
      inputs.nix-wrapper-modules.wrapperModules.mangowc
      ./mango-bindings.nix
    ];
    package = (pkgs.mangowc or pkgs.mango).overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./special-active-ipc.patch ];
    });
    duxPackage = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.dux-shell;
  };

  flake.modules.nixos.mango = { config, ... }: {
    imports = [
      mango.install
      modules.nixos.wayland
      modules.nixos.xdg-portals
      modules.nixos.desktop-default-session
    ];
    wrappers.mangowc.enable = true;
    services.displayManager.sessionPackages = [ config.wrappers.mangowc.wrapper ];
    xdg.portal.configPackages = [ config.wrappers.mangowc.wrapper ];
    custom.desktop.sessions.mango = {
      name = "mango";
      cmd = "${config.wrappers.mangowc.wrapper}/bin/mango";
    };
  };

  flake.modules.homeManager.mango-apps = {
    imports = [
      mango.install
      modules.homeManager.duxshell
    ];
    wrappers.mangowc.enable = true;
  };

  perSystem = { pkgs, ... }: {
    wrappers.packages.mangowc = !pkgs.stdenv.hostPlatform.isLinux;
  };
}
