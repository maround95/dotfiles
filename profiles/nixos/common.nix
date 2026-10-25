{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.profile-common = { pkgs, ... }: {
    imports = [
      nixos.nix
      nixos.sudo
      nixos.polkit
      nixos.sops

      nixos.boot-systemd-boot
      nixos.boot-systemd-initrd
      nixos.boot-secureboot

      nixos.audio
      nixos.bluetooth
      nixos.networking
      nixos.udev

      nixos.kanata
      nixos.ntp

      nixos.console
      nixos.env
      nixos.fonts
      nixos.latest-kernel
      nixos.xkb

      nixos.git
      nixos.zsh
      nixos.nix-ld
      nixos.misc-tools
    ];

    time.timeZone = "Europe/Berlin";
    i18n.defaultLocale = "en_US.UTF-8";

    environment.systemPackages = with pkgs; [ curl ];
  };
}
