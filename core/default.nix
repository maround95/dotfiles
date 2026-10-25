{ inputs, ... }:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    ./flake-options.nix # declare options first

    ./pkgs.nix
    ./constructors.nix
  ];
}
