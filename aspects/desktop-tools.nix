{ lib, ... }:
{
  flake.modules.homeManager.desktop-tools =
    { config, pkgs, ... }:
    let
      targets = config.custom.desktop.shellTargets.waybar;
    in
    {
      home.packages =
        (with pkgs; [
          file-roller
          grim
          imv
          nautilus
          pavucontrol
          slurp
          swappy
          wf-recorder
          wl-clipboard
          xdg-utils
        ])
        ++ lib.optional (targets != [ ]) pkgs.cliphist;

      systemd.user.services = lib.mkIf (targets != [ ]) (
        lib.genAttrs [ "cliphist-text-watcher" "cliphist-image-watcher" ] (name: {
          Unit = {
            Description = "${
              if name == "cliphist-text-watcher" then "Text" else "Image"
            } clipboard history watcher";
            After = targets;
            PartOf = targets;
            ConditionEnvironment = "WAYLAND_DISPLAY";
          };

          Service = {
            ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --type ${
              if name == "cliphist-text-watcher" then "text" else "image"
            } --watch ${pkgs.cliphist}/bin/cliphist store";
            Restart = "on-failure";
          };

          Install.WantedBy = targets;
        })
      );
    };
}
