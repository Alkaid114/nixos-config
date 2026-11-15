{
  config,
  lib,
  pkgs,
  ...
}:
{
  time.timeZone = "Asia/Shanghai";
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_MESSAGES = "zh_CN.UTF-8";
      LC_TIME = "zh_CN.UTF-8";
      LC_NUMERIC = "zh_CN.UTF-8";
      LC_MONETARY = "zh_CN.UTF-8";
      LC_PAPER = "zh_CN.UTF-8";
      LC_NAME = "zh_CN.UTF-8";
      LC_ADDRESS = "zh_CN.UTF-8";
      LC_TELEPHONE = "zh_CN.UTF-8";
      LC_IDENTIFICATION = "zh_CN.UTF-8";
      LC_MEASUREMENT = "zh_CN.UTF-8";
    };
  };
  environment.systemPackages = with pkgs; [
    pciutils
    usbutils
  ];
  services.envfs.enable = true;
  programs.nix-ld = {
    enable = true;
    libraries =
      with pkgs;
      [
        stdenv.cc.cc
        glibc
        zlib
        openssl

        icu
        libxml2
        libuuid
        libsecret
        glib

        atk
        at-spi2-atk
        cairo
        pango
        gdk-pixbuf
        gtk3
        gtk2
        wayland
        libxkbcommon
        libGL
        mesa
        libX11
        libXcursor
        libXcomposite
        libXdamage
        libXext
        libXfixes
        libXi
        libXrender
        libXtst
        libXrandr
        vulkan-loader

        alsa-lib
        libpulseaudio

        nspr
        nss

        # bundled Qt5 需要这些
        fontconfig
        freetype
        dbus
        libdrm
        krb5
        libxcb
        libxcb-image
        libxcb-keysyms
        libxcb-render-util
        libxcb-wm
        libice
        libsm
      ]
      ++ lib.optionals config.my.hardware.nvidia.enable [
        pkgs.cudaPackages.cuda_cudart
        config.hardware.nvidia.package
      ];
  };
}
