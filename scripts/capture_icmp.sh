#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT_DIR/captures/icmp_two_ns.pcap"
mkdir -p "$ROOT_DIR/captures"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi
if ! ip netns list | grep -q '^ns1'; then
  echo "Create the two-namespace topology first: sudo ./scripts/setup_two_ns.sh" >&2
  exit 1
fi

rm -f "$OUT"
echo "Capturing ICMP in ns1; generating ping traffic..."
timeout 8 ip netns exec ns1 tcpdump -U -i veth-ns1 -w "$OUT" icmp &
CAP_PID=$!
sleep 1
ip netns exec ns1 ping -c 4 10.10.1.2 || true
wait "$CAP_PID" || true

chown "${SUDO_USER:-root}" "$OUT" 2>/dev/null || true
echo "Capture saved to: $OUT"
