{ pkgs, ... }:
let
  honk = pkgs.callPackage ../../packages/honk.nix { };

  assets = pkgs.symlinkJoin {
    name = "honk-assets";
    paths = with pkgs; [
      v2ray-geoip
      v2ray-domain-list-community
    ];
  };
in
{
  environment.systemPackages = [ honk ];

  systemd.tmpfiles.rules = [
    "d /etc/honk 0700 root root -"
    "d /var/lib/honk 0700 root root -"
    # Seed only: an existing /etc/honk/config.dae is never overwritten.
    "C /etc/honk/config.dae 0600 root root - ${./honk-config.dae}"
  ];

  systemd.services.honk-core = {
    description = "honk transparent proxy engine";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    conflicts = [ "dae.service" ];
    environment = {
      DAE_LOCATION_ASSET = "${assets}/share/v2ray";
    };
    serviceConfig = {
      Type = "notify";
      User = "root";
      WorkingDirectory = "/var/lib/honk";
      ExecStart = "${honk}/bin/honk-core --config /etc/honk/config.dae --disable-timestamp";
      ExecReload = "${honk}/bin/honk-core reload";
      Restart = "on-failure";
      RestartSec = "2s";
      TimeoutStopSec = "30s";
      LimitNOFILE = 1048576;
      LimitMEMLOCK = "infinity";
      UMask = "0077";
    };
  };
}
