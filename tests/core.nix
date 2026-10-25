# Evaluation only; run from the repository root (no builds or activations):
# nix eval --impure --json --expr 'import ./tests/core.nix { flake = builtins.getFlake (toString ./.); }'
{ flake }:
let
  lib = flake.nixosConfigurations.nova.pkgs.lib;
  failures = config: map (a: a.message) (builtins.filter (a: !a.assertion) config.assertions);
  account = config: user: homeDirectory:
    config.users.users.${user}.name == user
    && config.users.users.${user}.home == homeDirectory
    && config.home-manager.users.${user}.home.username == user
    && config.home-manager.users.${user}.home.homeDirectory == homeDirectory;
  concreteLinux = lib.genAttrs [ "ares" "nova" "vega" "zeus" ] (
    name:
    let
      output = flake.nixosConfigurations.${name};
      config = output.config;
    in
    {
      accounts =
        builtins.attrNames config.home-manager.users == [ "maroun" "root" ]
        && account config "maroun" "/home/maroun"
        && account config "root" "/root";
      assertions = failures config == [ ]
        && lib.all (home: failures home == [ ]) (builtins.attrValues config.home-manager.users);
      platform = output.pkgs.stdenv.hostPlatform.isLinux;
    }
  );
  lyra = flake.darwinConfigurations.lyra;
  standalone = platform: system:
    flake.lib.core.mkHomeOutput {
      name = "core-check-${platform}";
      inherit system platform;
      user = "check";
      modules = [
        flake.modules.homeManager.${"platform-${platform}"}
        flake.modules.homeManager.profile-base
      ];
    };
  standaloneChecks = lib.genAttrs [ "linux" "darwin" "wsl" ] (
    platform:
    let
      isDarwin = platform == "darwin";
      output = standalone platform (if isDarwin then "aarch64-darwin" else "x86_64-linux");
    in
    {
      account = output.config.home.username == "check"
        && output.config.home.homeDirectory == (if isDarwin then "/Users/check" else "/home/check");
      assertions = failures output.config == [ ];
      platform = if isDarwin then output.pkgs.stdenv.hostPlatform.isDarwin
        else output.pkgs.stdenv.hostPlatform.isLinux;
    }
  );
  # Output labels must not override explicitly composed native hostnames.
  namedLinux = flake.lib.core.mkNixosOutput {
    name = "core-output-linux";
    system = "x86_64-linux";
    modules = [ { networking.hostName = "core-host-linux"; } ];
  };
  namedDarwin = flake.lib.core.mkDarwinOutput {
    name = "core-output-darwin";
    system = "aarch64-darwin";
    modules = [ { networking.hostName = "core-host-darwin"; } ];
  };
  checks = {
    inherit concreteLinux;
    concreteDarwin = {
      accounts = builtins.attrNames lyra.config.home-manager.users == [ "mdeeb" ]
        && account lyra.config "mdeeb" "/Users/mdeeb";
      assertions = failures lyra.config == [ ]
        && failures lyra.config.home-manager.users.mdeeb == [ ];
      platform = lyra.pkgs.stdenv.hostPlatform.isDarwin;
    };
    standalone = standaloneChecks;
    outputNameSeparation = {
      linux = namedLinux.config.networking.hostName == "core-host-linux";
      darwin = namedDarwin.config.networking.hostName == "core-host-darwin";
    };
  };
  failed = prefix: values:
    lib.concatLists (lib.mapAttrsToList (
      name: value:
      let path = prefix + name;
      in if builtins.isAttrs value then failed "${path}." value
      else lib.optional (!value) path
    ) values);
  failedChecks = failed "" checks;
in
assert lib.assertMsg (failedChecks == [ ])
  "Core evaluations failed: ${lib.concatStringsSep ", " failedChecks}";
checks
