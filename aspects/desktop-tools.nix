{ ... }:
{
  flake.modules.homeManager.desktop-tools = { pkgs, ... }: {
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
  };
}
