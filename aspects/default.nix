{
  imports = [
    ./primary-user
    ./boot.nix
    ./nix.nix
    ./sudo.nix
    ./polkit.nix
    ./sops.nix
    ./audio.nix
    ./bluetooth.nix
    ./ntp.nix
    ./console.nix
    ./env.nix
    ./fonts.nix
    ./latest-kernel.nix
    ./zram-swap.nix
    ./xkb.nix
    ./nix-ld.nix
    ./misc-tools.nix
    ./git.nix
    ./zsh.nix
    ./direnv.nix
    ./readline.nix
    ./starship.nix
    ./zoxide.nix
    ./lazygit.nix
    ./yazi.nix
    ./tmux
    ./workmux
    ./zellij
    ./nvim.nix
    ./kanata
    ./aerospace.nix
    ./networking.nix
    ./udev.nix
    ./libvirt.nix
    ./podman.nix
    ./docker.nix
    ./wayland.nix
    ./desktop-shell
    ./duxshell
    ./hyprland.nix
    ./hyprland-apps.nix
    ./plasma.nix
    ./sway.nix
    ./greetd.nix
    ./avahi.nix
    ./flatpak.nix
    ./kdeconnect.nix
    ./playerctld.nix
    ./firefox
    ./theme
    ./wallust
    ./steam.nix
    ./ollama.nix
    ./sshd.nix
    ./desktop-default-session
    ./home-manager.nix
  ];

  flake.modules.homeManager = {
    dunst = ./dunst.nix;
    awww = ./awww.nix;
    swayosd = ./swayosd.nix;
    rofi = ./rofi;
    waybar = ./waybar;
    wlogout = ./wlogout;
    kitty = ./kitty.nix;
    brave = ./brave.nix;
    discord = ./discord.nix;
    xdg-desktop = ./xdg-desktop.nix;
    desktop-tools = ./desktop-tools.nix;
  };
}
