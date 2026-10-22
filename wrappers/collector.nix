{ config, inputs, ... }:
{
  imports = [ inputs.nix-wrapper-modules.flakeModules.wrappers ];

  flake.wrappers.mangowc =
    { wlib, pkgs, lib, ... }:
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
    { pkgs, ... }:
    let
      mango = config.flake.wrappers.mangowc.wrap ({ ... }: {
        inherit pkgs;
        imports = [ ./mango-bindings.nix ];
      });
    in
    {
      environment.systemPackages = [ mango ];
      custom.desktop.sessions.mango = {
        name = "mango";
        cmd = "${mango}/bin/mango";
      };
    };

  flake.modules.homeManager.mango-apps =
    { pkgs, ... }:
    let
      mango = config.flake.wrappers.mangowc.wrap ({ ... }: {
        inherit pkgs;
        imports = [ ./mango-bindings.nix ];
      });
    in
    {
      home.packages = [ mango ];
      custom.desktop.sessionTargets.mango = "mango-session.target";
    };

  perSystem =
    { pkgs, ... }:
    {
      wrappers.packages.mangowc = !pkgs.stdenv.hostPlatform.isLinux;
    };
}
