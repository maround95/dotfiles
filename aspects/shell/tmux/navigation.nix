{ pkgs, tmuxTools }:
let
  inherit (pkgs) lib;
  commands = {
    left = "${tmuxTools}/bin/tmux-nav pane left";
    right = "${tmuxTools}/bin/tmux-nav pane right";
    up = "${pkgs.tmux}/bin/tmux select-pane -U -Z";
    down = "${pkgs.tmux}/bin/tmux select-pane -D -Z";
  };
in
lib.mapAttrs (
  direction: command:
  lib.mkOption {
    type = lib.types.str;
    default = toString (pkgs.writeShellScript "tmux-nav-${direction}" ''
      [ -n "''${TMUX:-}" ] || exit 0
      exec ${command}
    '');
    description = "Executable for ${direction} navigation, shared by tmux and mvim.";
  }
) commands
