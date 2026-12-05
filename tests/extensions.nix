# Evaluation only: synthetic native contributions, no private repository needed.
{ flake }:
let
  lib = flake.inputs.nixpkgs.lib;
  withSecrets = secrets: (import ../flake.nix).outputs (flake.inputs // {
    self = flake;
    inherit secrets;
  });
  extended = withSecrets {
    flakeModules.default = {
      flake.modules = {
        nixos.profile-common = {
          environment.sessionVariables.PRIVATE_SHARED = "yes";
        };
        homeManager.profile-base = {
          home.sessionVariables.PRIVATE_SHARED = "yes";
        };
      };
    };
    nixosModules.nova = { inputs, channels, ... }: {
      environment.sessionVariables.PRIVATE_HOST = "nova";
      home-manager.users.root.home.sessionVariables.SYSTEM_CONTRIBUTION = "yes";
      assertions = [ {
        assertion = inputs ? nixpkgs && channels ? unstable;
        message = "Private system module arguments must remain available.";
      } ];
    };
    darwinModules.lyra = {
      environment.variables.PRIVATE_HOST = "lyra";
      home-manager.users.mdeeb.home.sessionVariables.SYSTEM_CONTRIBUTION = "yes";
    };
    homeManagerModules = {
      nova-maroun = { lib, ... }: {
        custom.duxshell.layout = lib.mkForce "bar";
      };
      nova-root = { inputs, channels, ... }: {
        home.sessionVariables.PRIVATE_USER = "nova-root";
        assertions = [ {
          assertion = inputs ? nixpkgs && channels ? unstable;
          message = "Private Home Manager module arguments must remain available.";
        } ];
      };
      lyra-mdeeb.home.sessionVariables.PRIVATE_USER = "lyra-mdeeb";
    };
  };
  public = flake.nixosConfigurations.nova.config;
  nova = extended.nixosConfigurations.nova.config;
  ares = extended.nixosConfigurations.ares.config;
  lyra = extended.darwinConfigurations.lyra.config;
  root = nova.home-manager.users.root;
  rejected = class: name: family: host:
    let
      legacy = withSecrets {
        flakeModules.default.flake.modules.${class}.${name} = { };
      };
    in !(builtins.tryEval legacy.${family}.${host}.config.networking.hostName).success;
  linuxHosts = [ "ares" "nova" "vega" "zeus" ];
  legacyTargets =
    lib.concatMap (host: [
      { class = "nixos"; name = host; family = "nixosConfigurations"; inherit host; }
      { class = "homeManager"; name = "${host}-maroun"; family = "nixosConfigurations"; inherit host; }
      { class = "homeManager"; name = "${host}-root"; family = "nixosConfigurations"; inherit host; }
    ]) linuxHosts
    ++ [
      { class = "darwin"; name = "lyra"; family = "darwinConfigurations"; host = "lyra"; }
      { class = "homeManager"; name = "lyra-mdeeb"; family = "darwinConfigurations"; host = "lyra"; }
    ];
  checks = {
    publicOnly = public.networking.hostName == "nova"
      && !(public.environment.sessionVariables ? PRIVATE_HOST)
      && !(public.home-manager.users.root.home.sessionVariables ? PRIVATE_USER);
    nativeContributions = nova.environment.sessionVariables.PRIVATE_HOST == "nova"
      && root.home.sessionVariables.PRIVATE_USER == "nova-root"
      && root.home.sessionVariables.SYSTEM_CONTRIBUTION == "yes"
      && root.home.stateVersion == public.home-manager.users.root.home.stateVersion;
    sharedProfiles = nova.environment.sessionVariables.PRIVATE_SHARED == "yes"
      && ares.environment.sessionVariables.PRIVATE_SHARED == "yes"
      && root.home.sessionVariables.PRIVATE_SHARED == "yes"
      && ares.home-manager.users.root.home.sessionVariables.PRIVATE_SHARED == "yes"
      && !(ares.home-manager.users.root.home.sessionVariables ? PRIVATE_USER)
      && !(ares.environment.sessionVariables ? PRIVATE_HOST);
    userOverrides = nova.home-manager.users.maroun.custom.duxshell.layout == "bar"
      && public.home-manager.users.maroun.custom.duxshell.layout == "island";
    darwinContributions = lyra.environment.variables.PRIVATE_HOST == "lyra"
      && lyra.home-manager.users.mdeeb.home.sessionVariables.PRIVATE_USER == "lyra-mdeeb"
      && lyra.home-manager.users.mdeeb.home.sessionVariables.SYSTEM_CONTRIBUTION == "yes";
    privateArguments = lib.all (a: a.assertion) nova.assertions
      && lib.all (a: a.assertion) root.assertions;
    legacyContributionsRejected = lib.all (
      target: rejected target.class target.name target.family target.host
    ) legacyTargets;
    missingExportsAreOptional =
      (withSecrets { }).nixosConfigurations.nova.config.networking.hostName == "nova"
      && (withSecrets { }).darwinConfigurations.lyra.config.networking.hostName == "lyra";
    outputVariantsUseNativeExtension =
      let
        variant = extended.nixosConfigurations.nova.extendModules {
          modules = [ { networking.hostName = lib.mkForce "nova-variant"; } ];
        };
      in variant.config.networking.hostName == "nova-variant"
        && variant.config.environment.sessionVariables.PRIVATE_HOST == "nova"
        && variant.config.home-manager.users.root.home.sessionVariables.PRIVATE_USER == "nova-root";
  };
  failed = builtins.attrNames (lib.filterAttrs (_: passed: !passed) checks);
in
assert lib.assertMsg (failed == [ ]) "Extension regressions: ${lib.concatStringsSep ", " failed}";
checks
