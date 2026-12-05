{ lib, ... }:
{
  options.custom.desktop.shells = lib.genAttrs [ "hyprland" "mango" ] (
    _:
    lib.mkOption {
      type = lib.types.enum [
        "waybar"
        "dms"
      ];
      default = "waybar";
      description = "Desktop shell provider for this compositor.";
    }
  );
}
