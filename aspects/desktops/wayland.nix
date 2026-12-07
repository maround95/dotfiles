{ ... }:
{
  flake.modules.nixos.wayland = { pkgs, ... }: {
    security.polkit.enable = true;
    programs.dconf.enable = true;
    programs.xwayland.enable = true;
    services.graphical-desktop.enable = true;
    services.xserver.desktopManager.runXdgAutostartIfNone = true;
    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };

    environment.systemPackages = with pkgs; [
      wdisplays
      wl-clipboard
      wayland-utils
    ];
  };
}
