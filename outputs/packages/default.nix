{ ... }:
{
  perSystem = { pkgs, ... }: {
    packages = {
      betterfox = pkgs.callPackage ./betterfox { };
      firefox-csshacks = pkgs.callPackage ./firefox-csshacks { };
    }
    // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      aerospace_monitor_fix = pkgs.callPackage ./aerospace_monitor_fix { };
    };
  };
}
