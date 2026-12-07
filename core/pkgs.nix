{ inputs, ... }:
let
  sources = {
    stable = inputs.stable;
    unstable = inputs.unstable;
    unstable-small = inputs.unstable-small;
    nixpkgs-nova-kernel = inputs.nixpkgs-nova-kernel;
  };
in
{
  perSystem = { system, ... }:
    let
      channels = builtins.mapAttrs (_: source:
        import source {
          inherit system;
          config.allowUnfree = true;
        }
      ) sources;

      # Default per-system package set for flake-parts-native outputs such as
      # packages/checks/devShells. Individual host constructors may still pick
      # a different mainChannel from this same per-system channel context.
      pkgs = channels.unstable;
    in
    {
      _module.args = {
        inherit pkgs channels;
      };
    };
}
