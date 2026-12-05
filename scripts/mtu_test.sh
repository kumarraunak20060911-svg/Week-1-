#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi
if ! ip netns list | grep -q '^ns1' || ! ip netns list | grep -q '^ns2'; then
  echo "Create the two-namespace topology first: sudo ./scripts/setup_two_ns.sh" >&2
  exit 1
fi

ip -n ns1 link set veth-ns1 mtu 1200
ip -n ns2 link set veth-ns2 mtu 1200

echo "Link MTU is now 1200."
echo "Expected maximum IPv4 ping payload (no options): 1172 bytes."
echo
echo "Test 1172-byte payload (should fit):"
ip netns exec ns1 ping -4 -M do -s 1172 -c 3 10.10.1.2 || true
echo
echo "Test 1173-byte payload (should not fit):"
ip netns exec ns1 ping -4 -M do -s 1173 -c 3 10.10.1.2 || true
echo
echo "MTU remains 1200 for inspection. Restore with:"
echo "sudo ip -n ns1 link set veth-ns1 mtu 1500"
echo "sudo ip -n ns2 link set veth-ns2 mtu 1500"
