{ ... }:
{
  flake.modules.nixos.misc-tools = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      android-tools
      aria2
      bash
      bat
      btop
      clac
      cntr
      e2fsprogs
      fastfetch
      file
      fd
      fzf
      glibc
      htop
      hwinfo
      inotify-tools
      jq
      killall
      libnotify
      lm_sensors
      lshw
      lsof
      multipath-tools
      nmap
      ntfs3g
      parallel
      pciutils
      psmisc
      ripgrep
      rsync
      socat
      tldr
      tmux
      traceroute
      unzip
      usbutils
      wget
      yt-dlp
      zip
    ];
  };

  flake.modules.homeManager.misc-tools = { lib, pkgs, ... }: {
    home.packages =
      with pkgs;
      [
        android-tools
        aria2
        bash
        bat
        btop
        fastfetch
        file
        fd
        fzf
        jq
        nmap
        parallel
        ripgrep
        rsync
        socat
        tldr
        tmux
        unzip
        wget
        yt-dlp
        zip
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.traceroute ];
  };
}
