#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

ip netns del ns1 2>/dev/null || true
ip netns del ns2 2>/dev/null || true

ip netns add ns1
ip netns add ns2
ip link add veth-ns1 type veth peer name veth-ns2
ip link set veth-ns1 netns ns1
ip link set veth-ns2 netns ns2

ip -n ns1 link set lo up
ip -n ns2 link set lo up
ip -n ns1 addr add 10.10.1.1/24 dev veth-ns1
ip -n ns2 addr add 10.10.1.2/24 dev veth-ns2
ip -n ns1 link set veth-ns1 up
ip -n ns2 link set veth-ns2 up

echo "Two-namespace topology created."
ip -n ns1 -br addr
ip -n ns2 -br addr
echo "Test: ip netns exec ns1 ping -c 4 10.10.1.2"
