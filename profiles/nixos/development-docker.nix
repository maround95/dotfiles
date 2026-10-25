flakeModules:
{ inputs, pkgs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  key = toString ./development-docker.nix;
  imports = [
    flakeModules.nixos.libvirt
    flakeModules.nixos.docker
  ];

  environment.systemPackages = with pkgs; [
    inputs.fenix.packages.${system}.minimal.toolchain
    distrobox
    gcc
    python3
  ];
}
