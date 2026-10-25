{ inputs, config, ... }:
let
  secretsModulesFor = config.flake.lib.core.secretsModulesFor;
  flakeModules = config.flake.modules;
  embedded = { config, lib, pkgs, channels, outputName, ... }: {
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
      sharedModules = [
        # `name` is a config-time _module.args value, so cannot select imports.
        # The native submodule prefix carries the HM attribute key at import time.
        ({ _prefix, ... }: {
          imports = secretsModulesFor {
            family = "home";
            system = pkgs.stdenv.hostPlatform.system;
            inherit outputName;
            user = if _prefix == [ ] then null else lib.last _prefix;
          };
        })
      ];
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
