{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.profile-development = { inputs, pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
    in
    {
      imports = [ nixos.libvirt nixos.podman ];

      environment.systemPackages = with pkgs; [
        inputs.fenix.packages.${system}.minimal.toolchain
        distrobox
        gcc
        python3
      ];
    };
}
