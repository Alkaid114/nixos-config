{ pkgs, ... }:
{
  networking = {
    networkmanager = {
      enable = true;
      unmanaged = [
        "interface-name:Meta"
        "interface-name:Mihomo"
        "interface-name:FlClash"
        "interface-name:singbox"
      ];
      insertNameservers = [
        "223.5.5.5"
        "223.6.6.6"
        "2400:3200::1"
        "2400:3200:baba::1"
        "1.1.1.1"
      ];
    };
    firewall.enable = false;
    nftables.enable = true;
  };
  services.firewalld = {
    enable = true;
    zones = {
      trusted = {
        masquerade = true;
        interfaces = [
          "Meta"
          "Mihomo"
          "FlClash"
          "singbox"
        ];
      };
    };
  };
  environment.systemPackages = with pkgs; [
    firewalld-gui
  ];
}
