# core/flake-options.nix
{ lib, ... }:
{
  options.flake.lib = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf lib.types.raw);
    default = { };
    description = ''
      Project library output.

      Shape:
        flake.lib.<namespace>.<name>
    '';
  };
}
