#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

for ns in ns-left ns-router ns-right; do
  ip netns del "$ns" 2>/dev/null || true
done

ip netns add ns-left
ip netns add ns-router
ip netns add ns-right

ip link add veth-left type veth peer name veth-router-left
ip link add veth-right type veth peer name veth-router-right

ip link set veth-left netns ns-left
ip link set veth-router-left netns ns-router
ip link set veth-right netns ns-right
ip link set veth-router-right netns ns-router

for ns in ns-left ns-router ns-right; do
  ip -n "$ns" link set lo up
done

ip -n ns-left addr add 10.10.1.1/24 dev veth-left
ip -n ns-router addr add 10.10.1.254/24 dev veth-router-left
ip -n ns-router addr add 10.10.2.254/24 dev veth-router-right
ip -n ns-right addr add 10.10.2.2/24 dev veth-right

for pair in "ns-left veth-left" "ns-router veth-router-left" \
            "ns-router veth-router-right" "ns-right veth-right"; do
  read -r ns dev <<< "$pair"
  ip -n "$ns" link set "$dev" up
done

ip -n ns-left route add default via 10.10.1.254
ip -n ns-right route add default via 10.10.2.254
ip netns exec ns-router sysctl -w net.ipv4.ip_forward=1 >/dev/null

echo "Three-namespace routed topology created."
echo "Router forwarding: $(ip netns exec ns-router sysctl -n net.ipv4.ip_forward)"
echo "Test: ip netns exec ns-left ping -c 4 10.10.2.2"
