{
  imports = [
    ./system/primary-user
    ./system/boot
    ./system/nix.nix
    ./system/sudo.nix
    ./system/polkit.nix
    ./system/sops.nix
    ./system/ntp.nix
    ./system/console.nix
    ./system/env.nix
    ./system/latest-kernel.nix
    ./system/zram-swap.nix
    ./system/nix-ld.nix
    ./system/misc-tools.nix
    ./system/home-manager.nix

    ./hardware/audio.nix
    ./hardware/bluetooth.nix
    ./hardware/xkb.nix
    ./hardware/kanata
    ./hardware/logitech-g502-wakeup.nix

    ./shell/git.nix
    ./shell/zsh.nix
    ./shell/direnv.nix
    ./shell/readline.nix
    ./shell/starship.nix
    ./shell/zoxide.nix
    ./shell/lazygit.nix
    ./shell/yazi.nix
    ./shell/tmux
    ./shell/workmux
    ./shell/zellij
    ./shell/mvim.nix

    ./network/networking.nix
    ./network/avahi.nix
    ./network/sshd.nix
    ./development/libvirt.nix
    ./development/podman.nix
    ./development/docker.nix
    ./development/ollama.nix

    ./desktops/aerospace.nix
    ./desktops/wayland.nix
    ./desktops/desktop-shell
    ./desktops/desktop-default-session
    ./desktops/duxshell
    ./desktops/hyprland/hyprland.nix
    ./desktops/mango/mango.nix
    ./desktops/plasma.nix
    ./desktops/sway.nix
    ./desktops/greetd.nix
    ./desktops/waybar

    ./desktop-apps/dunst.nix
    ./desktop-apps/awww.nix
    ./desktop-apps/swayosd.nix
    ./desktop-apps/rofi
    ./desktop-apps/wlogout
    ./desktop-apps/flatpak.nix
    ./desktop-apps/kdeconnect.nix
    ./desktop-apps/playerctld.nix
    ./desktop-apps/kitty.nix
    ./desktop-apps/firefox
    ./desktop-apps/brave.nix
    ./desktop-apps/discord.nix
    ./desktop-apps/xdg-desktop.nix
    ./desktop-apps/desktop-tools.nix
    ./desktop-apps/steam.nix

    ./appearance/fonts.nix
    ./appearance/theme
    ./appearance/wallust
  ];
}
