#!/usr/bin/env python3
"""Convert the Clash subscription into a sing-box configuration.

Proxies, proxy groups and routing rules come from the Clash profile; DNS,
TUN and the rule-set paths come from template.json. Rules are merged when
adjacent and pointing at the same outbound, which keeps the ~9800 provider
rules down to a few hundred objects.
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile
import urllib.request

import yaml

REJECT_TAG = "REJECT"
DIRECT_TAG = "direct"
GLOBAL_TAG = "global"

RULE_KINDS = {
    "DOMAIN": "domain",
    "DOMAIN-SUFFIX": "domain_suffix",
    "DOMAIN-KEYWORD": "domain_keyword",
    "IP-CIDR": "ip_cidr",
    "IP-CIDR6": "ip_cidr",
    "DST-PORT": "port",
}


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "clash-verge/2.0"})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


def map_member(name):
    if name == "DIRECT":
        return DIRECT_TAG
    if name in ("REJECT", "REJECT-DROP"):
        return REJECT_TAG
    return name


def convert_proxy(proxy):
    name = proxy["name"]
    kind = proxy["type"]
    if kind == "ss":
        if proxy.get("plugin"):
            raise SystemExit(f"unsupported ss plugin on proxy {name!r}")
        return {
            "type": "shadowsocks",
            "tag": name,
            "server": proxy["server"],
            "server_port": int(proxy["port"]),
            "method": proxy["cipher"],
            "password": proxy["password"],
        }
    if kind == "vmess":
        outbound = {
            "type": "vmess",
            "tag": name,
            "server": proxy["server"],
            "server_port": int(proxy["port"]),
            "uuid": proxy["uuid"],
            "security": proxy.get("cipher") or "auto",
            "alter_id": int(proxy.get("alterId") or 0),
        }
        if proxy.get("tls"):
            tls = {"enabled": True}
            server_name = proxy.get("servername") or proxy.get("sni")
            if server_name:
                tls["server_name"] = server_name
            if proxy.get("skip-cert-verify"):
                tls["insecure"] = True
            outbound["tls"] = tls
        network = proxy.get("network", "tcp")
        if network == "ws":
            ws = proxy.get("ws-opts") or {}
            transport = {"type": "ws", "path": ws.get("path") or "/"}
            if ws.get("headers"):
                transport["headers"] = ws["headers"]
            outbound["transport"] = transport
        elif network != "tcp":
            raise SystemExit(f"unsupported vmess network {network!r} on proxy {name!r}")
        return outbound
    raise SystemExit(f"unsupported proxy type {kind!r} on proxy {name!r}")


def convert_group(group):
    members = []
    for member in group.get("proxies") or []:
        tag = map_member(member)
        if tag not in members:
            members.append(tag)
    if not members:
        raise SystemExit(f"proxy group {group['name']!r} has no members")
    return {"type": "selector", "tag": group["name"], "outbounds": members}


def append_rule(rules, key, value, outbound):
    last = rules[-1] if rules else None
    if (
        last is not None
        and set(last) == {key, "outbound"}
        and last["outbound"] == outbound
    ):
        last[key].append(value)
        return
    rules.append({key: [value], "outbound": outbound})


def convert_rules(clash_rules):
    rules = []
    final = None
    for raw in clash_rules:
        parts = [part.strip() for part in raw.split(",")]
        kind = parts[0].upper()
        if kind == "MATCH":
            final = map_member(parts[1])
            continue
        if kind == "GEOIP":
            if parts[1].upper() != "CN":
                raise SystemExit(f"unsupported GEOIP rule: {raw!r}")
            rules.append({"rule_set": "geoip-cn", "outbound": map_member(parts[2])})
            continue
        key = RULE_KINDS.get(kind)
        if key is None:
            raise SystemExit(f"unsupported rule type: {raw!r}")
        value = parts[1]
        if key == "port":
            value = int(value)
        append_rule(rules, key, value, map_member(parts[2]))
    if final is None:
        raise SystemExit("subscription has no MATCH rule")
    return rules, final


def build_config(profile, template):
    proxies = profile.get("proxies") or []
    groups = profile.get("proxy-groups") or []
    nodes = [convert_proxy(proxy) for proxy in proxies]

    tags = [node["tag"] for node in nodes]
    if len(set(tags)) != len(tags):
        raise SystemExit("subscription contains duplicate proxy names")

    group_tags = {group["name"] for group in groups}
    node_tags = set(tags)
    for group in groups:
        for member in group.get("proxies") or []:
            mapped = map_member(member)
            if mapped not in node_tags and mapped not in group_tags and mapped not in (
                DIRECT_TAG,
                REJECT_TAG,
            ):
                raise SystemExit(
                    f"proxy group {group['name']!r} references unknown member {member!r}"
                )

    outbounds = [{"type": "selector", "tag": GLOBAL_TAG, "outbounds": tags + [DIRECT_TAG]}]
    outbounds.extend(nodes)
    outbounds.extend(convert_group(group) for group in groups)
    outbounds.append({"type": "direct", "tag": DIRECT_TAG})
    outbounds.append({"type": "block", "tag": REJECT_TAG})

    config = json.loads(json.dumps(template))
    config["outbounds"] = outbounds

    rule_sets = {rule_set["tag"] for rule_set in config.get("route", {}).get("rule_set", [])}
    for tag in ("geoip-cn", "geosite-cn"):
        if tag not in rule_sets:
            raise SystemExit(f"template is missing rule-set {tag!r}")

    rules, default_outbound = convert_rules(profile.get("rules") or [])
    config["route"]["rules"].extend(rules)
    config["route"]["final"] = default_outbound
    return config


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--subscription-file", required=True)
    parser.add_argument("--template", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    try:
        with open(args.subscription_file, encoding="utf-8") as file:
            url = file.read().strip()
    except FileNotFoundError:
        raise SystemExit(f"subscription file not found: {args.subscription_file}")
    if not url:
        raise SystemExit(f"subscription file is empty: {args.subscription_file}")

    with open(args.template, encoding="utf-8") as file:
        template = json.load(file)

    profile = yaml.safe_load(fetch(url))
    if not isinstance(profile, dict):
        raise SystemExit("subscription did not return a Clash YAML profile")

    config = build_config(profile, template)

    output_dir = os.path.dirname(args.output)
    os.makedirs(output_dir, mode=0o755, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=output_dir, delete=False
    ) as temp:
        json.dump(config, temp, ensure_ascii=False, indent=2)
        temp.write("\n")
        temporary_path = temp.name
    os.chmod(temporary_path, 0o644)
    try:
        subprocess.run(["sing-box", "check", "-c", temporary_path], check=True)
        os.replace(temporary_path, args.output)
    except BaseException:
        os.unlink(temporary_path)
        raise
    print(
        f"wrote {args.output}: {len(config['outbounds'])} outbounds, "
        f"{len(config['route']['rules'])} route rules",
        file=sys.stderr,
    )


if __name__ == "__main__":
    main()
