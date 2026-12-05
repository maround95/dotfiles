{ config, ... }:
let
  home = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.profile-shell-maroun = { pkgs, ... }: {
    imports = [
      home.profile-base
      home.git
      home.zsh
      home.direnv
      home.readline
      home.starship
      home.zoxide
      home.lazygit
      home.yazi
      home.tmux
      home.workmux
      home.zellij
      home.nvim
    ];

    custom.identity = {
      name = "Maroun Deeb";
      email = null;
    };

    home.packages = with pkgs; [ ripgrep ];
  };
}
