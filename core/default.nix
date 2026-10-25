{ inputs, ... }:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    ./flake-options.nix # declare options first

    ./pkgs.nix
    ./private.nix
    ./constructors.nix
  ];
}
