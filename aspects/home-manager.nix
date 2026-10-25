{ inputs, config, ... }:
let
  flakeModules = config.flake.modules;
  embedded = { config, lib, pkgs, channels, ... }: {
    # Keep the system account authoritative, including nonstandard homes.
    users.users = lib.mapAttrs (user: _: {
      home = lib.mkDefault (
        if user == "root" then "/root"
        else if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${user}"
        else "/home/${user}"
      );
    }) config.home-manager.users;

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = { inherit inputs channels flakeModules; };
    };
  };
in
{
  flake.modules.nixos.homeManager.imports = [
    inputs.home-manager.nixosModules.home-manager
    embedded
  ];
  flake.modules.darwin.homeManager.imports = [
    inputs.home-manager.darwinModules.home-manager
    embedded
  ];
}
