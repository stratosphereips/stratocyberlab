#!/usr/bin/env bash
set -euo pipefail

slips_commit=e7b9dbad9fbe134a99f53330a2d744b7c4a99a12
kit=/opt/slips-classroom
patch="${1:?Usage: install-slips.sh <classroom patch>}"
checkout="$(mktemp -d)"
trap 'rm -rf -- "$checkout"' EXIT

mkdir -p "$kit/src" "$kit/runs"
git -C "$checkout" init -q
git -C "$checkout" fetch -q --depth=1 \
    https://github.com/stratosphereips/StratosphereLinuxIPS.git "$slips_commit"
test "$(git -C "$checkout" rev-parse FETCH_HEAD)" = "$slips_commit"

cd "$kit/src"
git -C "$checkout" archive FETCH_HEAD | python3 -c \
    'import sys, tarfile; tarfile.open(fileobj=sys.stdin.buffer, mode="r|").extractall(filter="data")'
git apply --no-index "$patch"

sed -e 's/^  analysis_direction: out$/  analysis_direction: all/' \
    -e 's/^  enable_online_whitelist: True$/  enable_online_whitelist: False/' \
    config/slips.yaml > "$kit/pcap.yaml"
sed -e "s|^  pcapfilter: ''$|  pcapfilter: 'arp or (ip and net 172.20.0.0/16)'|" \
    -e 's/^   listen_port: 6668$/   listen_port: 16668/' \
    -e 's/^   rendezvous: slips$/   rendezvous: slips-classroom/' \
    "$kit/pcap.yaml" > "$kit/live.yaml"
