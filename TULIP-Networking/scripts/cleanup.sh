#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

for ns in ns1 ns2 ns-left ns-router ns-right; do
  ip netns del "$ns" 2>/dev/null || true
done

echo "TULIP lab namespaces removed."
