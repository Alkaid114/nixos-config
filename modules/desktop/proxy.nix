{
  config,
  pkgs,
  username,
  ...
}:
let
  flclashUnwrapped = pkgs.nur.repos.VZstless.flclash;
  flclash = pkgs.symlinkJoin {
    name = "flclash-${flclashUnwrapped.version}";
    paths = [ flclashUnwrapped ];
    postBuild = ''
      app=$out/app/flclash
      rm "$app/FlClash"
      cp ${flclashUnwrapped}/app/flclash/FlClash "$app/FlClash"

      rm "$out/bin/FlClash"
      sed \
        -e "s|'\$out/app/flclash/lib'|'${flclashUnwrapped}/app/flclash/lib'|g" \
        -e "s|^exec -a .*|exec -a \"\$0\" \"$app/FlClash\"  \"\$@\"|" \
        ${flclashUnwrapped}/bin/FlClash > $out/bin/FlClash
      chmod +x $out/bin/FlClash

      coreSha=$(sha256sum ${flclashUnwrapped}/app/flclash/FlClashCore | cut -d' ' -f1)
      manifest=$app/manifest.json
      oldSha=$(sed -n 's/.*"coreSha256":"\([0-9a-f]*\)".*/\1/p' "$manifest")
      rm "$manifest"
      sed "s/$oldSha/$coreSha/g" ${flclashUnwrapped}/app/flclash/manifest.json > "$manifest"

      helper=$app/FlClashHelperService
      rm "$helper"
      cp ${flclashUnwrapped}/app/flclash/FlClashHelperService "$helper"
      chmod u+w "$helper"
      grep -abo "$oldSha" "$helper" | cut -d: -f1 | while read -r offset; do
        printf '%s' "$coreSha" | dd of="$helper" bs=1 seek="$offset" conv=notrunc 2>/dev/null
      done
      chmod 555 "$helper"
    '';
    meta = flclashUnwrapped.meta;
  };
  flclashHelper = "${flclash}/app/flclash/FlClashHelperService";
  flclashHelperStart = pkgs.writeShellScript "flclash-helper-start" ''
    export FLCLASH_HELPER_OWNER_UID="$(id -u ${username})"
    export FLCLASH_HELPER_OWNER_GID="$(id -g ${username})"
    exec ${flclashHelper}
  '';
  flclashUserAutostart = pkgs.writeText "flclash-user-autostart.desktop" ''
    [Desktop Entry]
    Type=Application
    Name=FlClash
    Hidden=true
    Exec=${flclash}/bin/FlClash
    StartupNotify=false
    Terminal=false
  '';
in
{
  environment.systemPackages = [
    flclash
    (pkgs.makeAutostartItem {
      name = "flclash";
      package = flclash;
    })
  ];

  systemd.tmpfiles.rules = [
    "d /home/${username}/.config/autostart 0755 ${username} ${config.users.users.${username}.group}"
    "L+ /home/${username}/.config/autostart/FlClash.desktop - - - - ${flclashUserAutostart}"
  ];

  systemd.services.flclash-helper = {
    description = "FlClash Helper Service for TUN mode";
    after = [ "nftables.service" ];
    wantedBy = [ "multi-user.target" ];

    path = [ pkgs.coreutils ];

    serviceConfig = {
      Type = "simple";
      ExecStart = flclashHelperStart;
      Group = config.users.users.${username}.group;
      Restart = "on-failure";
      RestartSec = 5;
      RuntimeDirectory = "flclash";
      RuntimeDirectoryMode = "0755";
    };

    startLimitIntervalSec = 60;
    startLimitBurst = 5;
  };
}
