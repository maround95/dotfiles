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
    duxPackage = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.dux-shell;
  };

  flake.modules.nixos.mango = { config, ... }: {
    imports = [
      mango.install
      modules.nixos.wayland
      modules.nixos.xdg-portals
      modules.nixos.desktop-default-session
    ];
    programs.mango = {
      enable = true;
      package = config.wrappers.mangowc.wrapper;
    };
    wrappers.mangowc.enable = true;
    custom.desktop.sessions.mango = {
      name = "mango";
      cmd = "${config.programs.mango.package}/bin/mango";
    };
  };

  flake.modules.homeManager.mango-apps = {
    imports = [
      mango.install
      modules.homeManager.duxshell
      modules.homeManager.xdg-portals
    ];
    wrappers.mangowc.enable = true;
  };

  perSystem = { pkgs, ... }: {
    wrappers.packages.mangowc = !pkgs.stdenv.hostPlatform.isLinux;
  };
}
