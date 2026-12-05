{ lib, pkgs, config, ... }:
let
  loaderSettingsFormat = pkgs.formats.keyValue {
    mkKeyValue = k: v: if v == null then "" else lib.generators.mkKeyValueDefault { } " " k v;
  };
in
{
  options.custom.system.boot.systemd-boot.settings = lib.mkOption {
    type = lib.types.submodule {
      freeformType = loaderSettingsFormat.type;
    };
    description = "Configuration for systemd-boot loader.conf.";
  };

  config.custom.system.boot.systemd-boot.settings = {
    timeout = lib.mkDefault config.boot.loader.timeout;
    console-mode = lib.mkDefault config.boot.loader.systemd-boot.consoleMode;
    editor = lib.mkDefault config.boot.loader.systemd-boot.editor;
    default = lib.mkDefault "nixos-*";
  };
}
