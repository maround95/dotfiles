{
  config,
  lib,
  osConfig ? null,
  ...
}:
{
  options.custom.desktop = {
    shells = lib.genAttrs [ "hyprland" "mango" ] (
      compositor:
      lib.mkOption {
        type = lib.types.enum [
          "waybar"
          "dms"
        ];
        default =
          if osConfig == null then "waybar" else osConfig.custom.desktop.shells.${compositor} or "waybar";
        description = "Desktop shell provider for this compositor.";
      }
    );

    sessionTargets = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "User session targets contributed by compositor integrations.";
    };

    shellTargets = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.str);
      readOnly = true;
      description = "Configured session targets grouped by desktop shell provider.";
    };
  };

  config.custom.desktop.shellTargets = lib.genAttrs [ "waybar" "dms" ] (
    provider:
    lib.attrValues (
      lib.filterAttrs (
        compositor: _: config.custom.desktop.shells.${compositor} == provider
      ) config.custom.desktop.sessionTargets
    )
  );
}
