{ lib, ... }:
{
  flake.modules.homeManager.desktop-tools = { config, pkgs, ... }: {
    home.packages = with pkgs; [
      cliphist
      file-roller
      grim
      grimblast
      imv
      nautilus
      pavucontrol
      slurp
      swappy
      wf-recorder
      wl-clipboard
      xdg-utils
    ];

    systemd.user.services = lib.genAttrs [ "cliphist-text-watcher" "cliphist-image-watcher" ] (name: {
      Unit = {
        Description = "${
          if name == "cliphist-text-watcher" then "Text" else "Image"
        } clipboard history watcher";
        After = [ config.wayland.systemd.target ];
        PartOf = [ config.wayland.systemd.target ];
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };

      Service = {
        ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --type ${
          if name == "cliphist-text-watcher" then "text" else "image"
        } --watch ${pkgs.cliphist}/bin/cliphist store";
        Restart = "on-failure";
      };

      Install.WantedBy = [ config.wayland.systemd.target ];
    });
  };
}
