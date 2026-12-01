{ ... }:
{
  flake.modules.nixos.boot-systemd-boot = { lib, pkgs, config, ... }:
    let
      loaderSettingsFormat = pkgs.formats.keyValue {
        mkKeyValue = k: v: if v == null then "" else lib.generators.mkKeyValueDefault { } " " k v;
      };
      loaderConfigFile = loaderSettingsFormat.generate "loader.conf" config.custom.system.boot.systemd-boot.settings;
    in
    {
      imports = [ ./boot/systemd-boot-settings.nix ];

      config = {
        boot.loader = {
          systemd-boot = {
            enable = lib.mkDefault true;
            configurationLimit = 8;
            extraInstallCommands = ''
              cp ${loaderConfigFile} ${config.boot.loader.efi.efiSysMountPoint}/loader/loader.conf
            '';
          };

          efi.canTouchEfiVariables = true;
        };
      };
    };

  flake.modules.nixos.boot-systemd-initrd = { ... }: {
    # boot.initrd.systemd.enable = true; # removed, is now default
  };

  flake.modules.nixos.boot-secureboot = { inputs, lib, pkgs, config, ... }: {
    imports = [
      ./boot/systemd-boot-settings.nix
      inputs.lanzaboote.nixosModules.lanzaboote
    ];

    boot.loader.systemd-boot.enable = lib.mkForce false;
    boot.lanzaboote.enable = true;
    boot.lanzaboote.pkiBundle = "/etc/secureboot";
    boot.lanzaboote.settings = config.custom.system.boot.systemd-boot.settings;

    environment.systemPackages = [ pkgs.sbctl ];
  };
}
