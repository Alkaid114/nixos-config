{
  lib,
  username,
  pkgs,
  inputs,
  ...
}:
{
  nixpkgs.config = import ../../lib/nixpkgs.nix;
  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  nix.package = pkgs.nixVersions.latest;
  nix.settings = {
    nix-path = [ "nixpkgs=${inputs.nixpkgs}" ];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [
      "https://cache.nixos.org"
      # "https://mirrors.nju.edu.cn/nix-channels/store"
      # "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];
    extra-substituters = [
      "https://cache.nixos-cuda.org"
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
      "https://vzstless-nur.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "vzstless-nur.cachix.org-1:m9PoVZ5iQyNlsT2UHUD20nr0EJ2z1qiA9DhOTDWu3sA="
    ];
    builders-use-substitutes = true;
  };
  nix.gc = {
    automatic = lib.mkDefault true;
    dates = lib.mkDefault "weekly";
    options = lib.mkDefault "--delete-older-than 7d";
  };
  nix.settings.trusted-users = [ username ];
  programs.nh = {
    enable = true;
    flake = "/home/${username}/nixos-config";
  };
  environment.systemPackages = with pkgs; [
    nix-output-monitor
  ];
}
