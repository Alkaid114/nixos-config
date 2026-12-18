{ pkgs, inputs, ... }:
{
  imports = [
    inputs.linuxqq-wayland-fix.homeModules.default
  ];

  programs.linuxqq-wayland-fix.enable = true;

  home.packages = with pkgs; [
    qq
    # wechat
    thunderbird-bin
  ];
}
