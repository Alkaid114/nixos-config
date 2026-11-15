{
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    nixd
    nixfmt-tree
    git
    gnumake
    man-pages
    man-pages-posix
  ];
  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;
}
