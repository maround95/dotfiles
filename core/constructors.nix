{ inputs, lib, config, withSystem, ... }:
let
  secretsModulesFor = config.flake.lib.core.secretsModulesFor;
  specialArgs = channels: {
    inherit inputs channels;
    flakeModules = config.flake.modules;
  };
  embeddedHomes = name: system: homes: lib.optional (homes != { }) {
    home-manager.users = lib.mapAttrs (user: module: {
      imports = [ module ] ++ secretsModulesFor {
        family = "home";
        inherit system user;
        outputName = name;
      };
    }) homes;
  };
in
{
  flake.lib.core = {
    mkNixosOutput = { name, system, mainChannel ? "unstable", modules ? [ ], homes ? { } }:
      withSystem system ({ channels, ... }:
        inputs.nixpkgs.lib.nixosSystem {
          inherit system;
          pkgs = channels.${mainChannel};
          specialArgs = specialArgs channels;
          modules = modules ++ embeddedHomes name system homes ++ secretsModulesFor {
            family = "nixos";
            inherit system;
            outputName = name;
          };
        });

    mkDarwinOutput = { name, system, mainChannel ? "unstable", modules ? [ ], homes ? { } }:
      withSystem system ({ channels, ... }:
        inputs.darwin.lib.darwinSystem {
          inherit system;
          specialArgs = specialArgs channels;
          modules = [ { nixpkgs.pkgs = channels.${mainChannel}; } ]
            ++ modules ++ embeddedHomes name system homes ++ secretsModulesFor {
              family = "darwin";
              inherit system;
              outputName = name;
            };
        });

    mkHomeOutput =
      { name, system, user, mainChannel ? "unstable", modules ? [ ]
      , homeDirectory ? null
      }:
      withSystem system ({ channels, ... }:
        let pkgs = channels.${mainChannel};
        in inputs.home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = specialArgs channels;
          modules = [ {
            home.username = lib.mkDefault user;
            home.homeDirectory = lib.mkDefault (
              if homeDirectory != null then homeDirectory
              else if user == "root" then "/root"
              else if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${user}"
              else "/home/${user}"
            );
          } ] ++ modules ++ secretsModulesFor {
            family = "home";
            inherit system user;
            outputName = name;
          };
        });
  };
}
