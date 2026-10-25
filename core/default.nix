{ inputs, ... }:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    ./flake-options.nix # declare options first

    ./lib
    ./pkgs.nix
    ./target.nix
    ./private.nix
    ./constructors.nix
  ];
}
