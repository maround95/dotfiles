{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  toolchain = { inputs, pkgs, ... }: {
    imports = [ nixos.libvirt ];
    environment.systemPackages = with pkgs; [
      inputs.fenix.packages.${pkgs.stdenv.hostPlatform.system}.minimal.toolchain
      distrobox
      gcc
      python3
    ];
  };
in
{
  flake.modules.nixos.profile-development = {
    imports = [
      toolchain
      nixos.podman
    ];
  };
  flake.modules.nixos.profile-development-docker = {
    imports = [
      toolchain
      nixos.docker
    ];
  };
}
