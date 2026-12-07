{
  flake.modules.homeManager.desktop-tools = { pkgs, ... }: {
    home.packages = with pkgs; [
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
      brightnessctl
      playerctl
      wl-gammactl
      material-icons
      corefonts
    ];
  };
}
