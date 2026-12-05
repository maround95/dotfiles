{ config, inputs, ... }:
let
  modules = config.flake.modules;
  # Capture the outer registry so wrapper contributions in extended flakes
  # are honored too; inputs.self can still refer to the unextended flake.
  mkMango =
    { pkgs, backend }:
    config.flake.wrappers.mangowc.wrap {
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

  flake.wrappers.mangowc = ./mango-wrapper.nix;
  flake.modules.nixos.mango = { config, pkgs, ... }: {
    imports = [
      modules.nixos.desktop-shell
      modules.nixos.desktop-default-session
      ./mango-nixos.nix
    ];
    custom.desktop.mango.package = mkMango {
      inherit pkgs;
      backend = config.custom.desktop.shells.mango;
    };
  };
  flake.modules.homeManager.mango-apps =
    {
      config,
      pkgs,
      osConfig ? null,
      ...
    }:
    let
      systemMango = if osConfig == null then null else osConfig.custom.desktop.mango.package or null;
    in
    {
      imports = [
        modules.homeManager.desktop-shell
        ./mango-home.nix
      ];
      home.packages = [
        (
          if systemMango != null then
            systemMango
          else
            mkMango {
              inherit pkgs;
              backend = config.custom.desktop.shells.mango;
            }
        )
      ];
    };

  perSystem = { pkgs, ... }: {
    wrappers.packages.mangowc = !pkgs.stdenv.hostPlatform.isLinux;
  };
}
