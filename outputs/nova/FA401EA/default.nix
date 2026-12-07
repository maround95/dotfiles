{
  channels,
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = with inputs.hardware.nixosModules; [
    common-cpu-amd
    common-cpu-amd-pstate
    # common-cpu-amd-zenpower

    common-gpu-amd

    common-pc-laptop
    common-pc-laptop-ssd
  ];

  boot.extraModulePackages = with config.boot.kernelPackages; [ ];
  boot.kernelPackages = lib.mkForce channels.nixpkgs-nova-kernel.linuxPackages_latest;

  boot.kernelPatches = [
    {
      name = "asus-wmi-tuf-rgb-masks";
      patch = ./patches/0001-asus-wmi-tuf-rgb-masks.patch;
    }
    {
      name = "asus-wmi-fa401-rgb-state";
      patch = ./patches/0002-asus-wmi-fa401-rgb-state.patch;
    }
    {
      name = "asus-wmi-fa401-s0ix-keyboard";
      patch = ./patches/0003-asus-wmi-fa401-s0ix-keyboard.patch;
    }
  ];

  hardware = {
    amdgpu.initrd.enable = true;
  };

  services.asusd.enable = true;
  environment.systemPackages = with pkgs; [ asusctl ];

}
