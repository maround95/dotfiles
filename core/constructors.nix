{ inputs, lib, config, withSystem, ... }:
let
  specialArgs = channels: {
    inherit inputs channels;
    flakeModules = config.flake.modules;
  };
in
{
  flake.lib.core = {
    mkNixosOutput = { system, mainChannel ? "unstable", modules ? [ ] }:
      withSystem system ({ channels, ... }:
        inputs.nixpkgs.lib.nixosSystem {
          inherit system modules;
          pkgs = channels.${mainChannel};
          specialArgs = specialArgs channels;
        });

    mkDarwinOutput = { system, mainChannel ? "unstable", modules ? [ ] }:
      withSystem system ({ channels, ... }:
        inputs.darwin.lib.darwinSystem {
          inherit system;
          specialArgs = specialArgs channels;
          modules = [ { nixpkgs.pkgs = channels.${mainChannel}; } ]
            ++ modules;
        });

    mkHomeOutput =
      { system, user, mainChannel ? "unstable", modules ? [ ]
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
          } ] ++ modules;
        });
  };
}
