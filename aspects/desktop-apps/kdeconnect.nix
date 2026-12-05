{ ... }:
{
  flake.modules.nixos.kdeconnect = { ... }: {
    programs.kdeconnect.enable = true;

    networking.firewall = rec {
      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPortRanges = allowedTCPPortRanges;
    };
  };

  flake.modules.homeManager.kdeconnect = { lib, pkgs, ... }: {
    services.kdeconnect = {
      enable = true;
      indicator = true;
    };

    systemd.user.services.kdeconnect-indicator.Service.ExecStart = lib.mkForce ''
      ${pkgs.dbus}/bin/dbus-launch ${pkgs.kdePackages.kdeconnect-kde}/bin/kdeconnect-indicator
    '';
    systemd.user.services.kdeconnect.Service.ExecStart = lib.mkForce ''
      ${pkgs.dbus}/bin/dbus-launch ${pkgs.kdePackages.kdeconnect-kde}/bin/kdeconnectd
    '';
  };
}
