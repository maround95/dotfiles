{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    mos
  ];
  system.primaryUser = "mdeeb";
}
