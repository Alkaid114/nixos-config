{
  config,
  inputs,
  pkgs,
  ...
}:
let
  ruleSets = {
    geosite-cn = pkgs.fetchurl {
      name = "geosite-cn.srs";
      url = "https://raw.githubusercontent.com/SagerNet/sing-geosite/2e7430fc56a8e24d8311220dd891af95fe91dd9b/geosite-cn.srs";
      hash = "sha256-QGK2pZFAlHD4tt6OsjzuQSXAWbWRYNrR7+gmMoa6NqA=";
    };
    geoip-cn = pkgs.fetchurl {
      name = "geoip-cn.srs";
      url = "https://raw.githubusercontent.com/SagerNet/sing-geoip/66c864fcfe1535549e0658569cb514dbd35756ba/geoip-cn.srs";
      hash = "sha256-Ke0prS/uemDcGpTXPWgSonfgKv9GgiaJyDaL6cr0Xtg=";
    };
  };

  template = pkgs.writeText "sing-box-template.json" (
    builtins.replaceStrings
      [
        "@GEOIP_CN@"
        "@GEOSITE_CN@"
      ]
      [
        "${ruleSets.geoip-cn}"
        "${ruleSets.geosite-cn}"
      ]
      (builtins.readFile ./template.json)
  );

  outputDirectory = "/var/lib/sing-box-http";
  outputPath = "${outputDirectory}/config.json";

  converter = pkgs.writeShellApplication {
    name = "sing-box-config";
    runtimeInputs = [
      (pkgs.python3.withPackages (ps: [ ps.pyyaml ]))
      pkgs.sing-box
    ];
    text = ''
      exec python3 ${./convert.py} \
        --subscription-file ${config.age.secrets.sing-box-subscription.path} \
        --template ${template} \
        --output ${outputPath}
    '';
  };
in
{
  imports = [ inputs.sfd-nix.nixosModules.default ];

  programs.sing-box-for-desktop = {
    enable = true;
    settings = {
      startAtLogin = true;
      tray = {
        enable = true;
        keepInBackground = true;
      };
    };
  };

  systemd.services.sing-box-config = {
    description = "Generate the sing-box configuration from the Clash subscription";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${converter}/bin/sing-box-config";
      StateDirectory = "sing-box-http";
      UMask = "0022";
    };
    environment.SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
  };

  systemd.timers.sing-box-config = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitActiveSec = "6h";
      Persistent = true;
    };
  };

  systemd.services.sing-box-config-http = {
    description = "Serve the generated sing-box configuration";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.python3}/bin/python3 -m http.server 8787 --bind 127.0.0.1 --directory ${outputDirectory}";
      StateDirectory = "sing-box-http";
      Restart = "always";
      RestartSec = "3s";
    };
  };
}
