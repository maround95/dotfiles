# Evaluation only, with synthetic secrets and no real private consumers.
{ flake }:
let
  lib = flake.inputs.nixpkgs.lib;
  loader = inputs: (import ../core/private.nix { inherit inputs lib; }).flake.lib.core.secretsModulesFor;
  fixtures.modules.secrets = {
    nixos.x86_64-linux = {
      common = [ "nixos-common" ];
      outputs.nova.modules = [ "nixos-nova" ];
      outputs.nova-vm.modules = [ "nixos-vm" ];
    };
    darwin.aarch64-darwin = {
      common = [ "darwin-common" ];
      outputs.mac.modules = [ "darwin-mac" ];
    };
    home.x86_64-linux = {
      common = [ "home-common" ];
      outputs = {
        nova = {
          modules = [ "home-nova" ];
          users.root = [ "nova-root" ];
          users.maroun = [ "nova-maroun" ];
        };
        ares = {
          modules = [ "home-ares" ];
          users.root = [ "ares-root" ];
        };
      };
    };
  };
  load = loader { secrets = fixtures; };
  nixos = { family = "nixos"; system = "x86_64-linux"; outputName = "nova"; };
  darwin = { family = "darwin"; system = "aarch64-darwin"; outputName = "mac"; };
  home = { family = "home"; system = "x86_64-linux"; outputName = "nova"; user = "root"; };
  rejects = args: layer: value:
    let
      path = [ "modules" "secrets" args.family args.system ] ++ layer;
      result = loader { secrets = lib.setAttrByPath path value; } args;
    in
    !(builtins.tryEval (builtins.deepSeq result true)).success;
  invalid = [ null { } "singleton.nix" (args: { }) 1 ];
  # Re-evaluate the real flake graph with synthetic secrets, not production hooks.
  marker = value: { lib, ... }: {
    testSecretsLayers = lib.mkAfter [ value ];
  };
  synthetic = (import ../flake.nix).outputs (flake.inputs // {
    self = flake;
    secrets.modules.secrets.home.x86_64-linux = {
      common = [ ({ lib, ... }: {
        options.testSecretsLayers = lib.mkOption { type = lib.types.listOf lib.types.str; };
        config.testSecretsLayers = lib.mkAfter [ "common" ];
      }) ];
      outputs = {
        nova = {
          modules = [ (marker "nova") ];
          users.root = [ (marker "nova-root") ];
          users.maroun = [ (marker "nova-maroun") ];
        };
        ares = {
          modules = [ (marker "ares") ];
          users.root = [ (marker "ares-root") ];
        };
        variant = {
          modules = [ (marker "variant") ];
          users.root = [ (marker "variant-root") ];
        };
      };
    };
  });
  layers = output: user: output.config.home-manager.users.${user}.testSecretsLayers;
  variant = synthetic.lib.core.mkNixosOutput {
    name = "variant";
    system = "x86_64-linux";
    modules = [
      synthetic.modules.nixos.homeManager
      {
        networking.hostName = "nova";
        home-manager.users.root.home.stateVersion = "24.11";
      }
    ];
  };
  checks = {
    nixosOrder = load nixos == [ "nixos-common" "nixos-nova" ];
    darwinOrder = load darwin == [ "darwin-common" "darwin-mac" ];
    homeOrder = load home == [ "home-common" "home-nova" "nova-root" ];
    homeUserRouting = load (home // { user = "maroun"; }) == [ "home-common" "home-nova" "nova-maroun" ];
    homeOutputRouting = load (home // { outputName = "ares"; }) == [ "home-common" "home-ares" "ares-root" ];
    # Native list definitions are visited in reverse import order at equal priority.
    novaRootRouting = layers synthetic.nixosConfigurations.nova "root" == [ "nova-root" "nova" "common" ];
    aresRootRouting = layers synthetic.nixosConfigurations.ares "root" == [ "ares-root" "ares" "common" ];
    embeddedUserRouting = layers synthetic.nixosConfigurations.nova "maroun" == [ "nova-maroun" "nova" "common" ];
    embeddedOutputNotHostname = variant.config.networking.hostName == "nova"
      && variant.config.home-manager.users.root.home.username == "root"
      && layers variant "root" == [ "variant-root" "variant" "common" ];
    # A variant with the same host identity still selects its own output key.
    outputNotHostname = load (nixos // { outputName = "nova-vm"; }) == [ "nixos-common" "nixos-vm" ];
    absentInput = loader { } home == [ ];
    emptyStub = loader { secrets.templates = { }; } home == [ ];
    absentFamily = load (home // { family = "unknown"; }) == [ ];
    absentSystem = load (home // { system = "aarch64-linux"; }) == [ ];
    absentOutput = load (home // { outputName = "missing"; }) == [ "home-common" ];
    absentUser = load (home // { user = "missing"; }) == [ "home-common" "home-nova" ];
    noOutput = load (home // { outputName = null; }) == [ "home-common" ];
    noUser = load (builtins.removeAttrs home [ "user" ]) == [ "home-common" "home-nova" ];
    userOnly = loader {
      secrets.modules.secrets.home.x86_64-linux.outputs.nova.users.root = [ "user-only" ];
    } home == [ "user-only" ];
    outputOnly = loader {
      secrets.modules.secrets.home.x86_64-linux.outputs.nova.modules = [ "output-only" ];
    } home == [ "output-only" ];
    nonHomeIgnoresUsers = loader {
      secrets.modules.secrets.nixos.x86_64-linux.outputs.nova.users.root = null;
    } (nixos // { user = "root"; }) == [ ];
    malformedLayers = builtins.all (args:
      builtins.all (value:
        rejects args [ "common" ] value
        && rejects args [ "outputs" args.outputName "modules" ] value
        && (args.family != "home" || rejects args [ "outputs" args.outputName "users" "root" ] value)
      ) invalid
    ) [ nixos darwin home ];
  };
in
assert lib.assertMsg (builtins.all (x: x) (builtins.attrValues checks))
  "Secrets loader checks failed: ${lib.concatStringsSep ", " (builtins.attrNames (lib.filterAttrs (_: passed: !passed) checks))}";
checks
