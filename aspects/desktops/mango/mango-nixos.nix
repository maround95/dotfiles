{ config, lib, ... }:
let
  mango = config.custom.desktop.mango.package;
in
{
  options.custom.desktop.mango.package = lib.mkOption {
    type = lib.types.package;
    readOnly = true;
    description = "Mango wrapper used by the system login session.";
  };
  config = {
    environment.systemPackages = [ mango ];
    custom.desktop.sessions.mango = {
      name = "mango";
      cmd = "${mango}/bin/mango";
    };
  };
}
