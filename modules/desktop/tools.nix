{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    zip
    xz
    _7zz-rar
    unzip
    lm_sensors
    fastfetch
    file
    which
    tree
    zstd
    gnupg
    htop
    strace
    lsof
    lsd
    ffmpeg-full
    tealdeer
    ripgrep
    nvtop
    kdePackages.partitionmanager
    kdePackages.filelight
  ];

  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
  };

  services.flatpak.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
