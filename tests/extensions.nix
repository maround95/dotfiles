# Evaluation only: synthetic native contributions, no private repository needed.
{ flake }:
let
  extended = (import ../flake.nix).outputs (flake.inputs // {
    self = flake;
    secrets.flakeModules.default = {
      flake.modules = {
        nixos.profile-common = {
          environment.sessionVariables.PRIVATE_SHARED = "yes";
        };
        nixos.nova = {
          environment.sessionVariables.PRIVATE_HOST = "nova";
          home-manager.users.root.home.sessionVariables.SYSTEM_CONTRIBUTION = "yes";
        };
        homeManager.profile-base = {
          home.sessionVariables.PRIVATE_SHARED = "yes";
        };
        homeManager.nova-root = {
          home.sessionVariables.PRIVATE_USER = "nova-root";
        };
      };
    };
  });
  public = flake.nixosConfigurations.nova.config;
  nova = extended.nixosConfigurations.nova.config;
  ares = extended.nixosConfigurations.ares.config;
  root = nova.home-manager.users.root;
  # Importing a named node inherits all its native public/private contributions.
  variant = (extended.lib.core.mkNixosOutput {
    system = "x86_64-linux";
    modules = [ extended.modules.nixos.nova ];
  }).config;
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
      && !(ares.home-manager.users.root.home.sessionVariables ? PRIVATE_USER);
    inheritedNode = variant.environment.sessionVariables.PRIVATE_HOST == "nova"
      && variant.home-manager.users.root.home.sessionVariables.PRIVATE_USER == "nova-root";
  };
in
assert builtins.all (passed: passed) (builtins.attrValues checks);
checks
