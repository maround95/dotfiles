{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.libvirt = { pkgs, ... }: {
    imports = [ nixos.primary-user ];

    custom.primaryUserExtraGroups = [ "libvirtd" ];

    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    programs.virt-manager.enable = true;
    programs.dconf.enable = true;

    environment.systemPackages = with pkgs; [
      spice
      win-spice
      spice-gtk
    ];
  };
}
