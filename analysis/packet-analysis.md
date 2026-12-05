# Packet analysis – ICMP two-namespace capture

Capture: `captures/icmp_two_ns.pcap`

Observed from `tcpdump -nn -vv -c 4 -r captures/icmp_two_ns.pcap` (sequence 1 request and reply):

| Field | Echo Request | Echo Reply |
|---|---|---|
| Source IPv4 address | `10.10.1.1` | `10.10.1.2` |
| Destination IPv4 address | `10.10.1.2` | `10.10.1.1` |
| IPv4 protocol | `1` (`ICMP`) | `1` (`ICMP`) |
| TTL | `64` | `64` |
| Total length | `84` (20-byte IPv4 header + 8-byte ICMP header + 56-byte payload) | `84` (20-byte IPv4 header + 8-byte ICMP header + 56-byte payload) |
| ICMP type | `8` (`echo request`) | `0` (`echo reply`) |
| ICMP code | `0` | `0` |
| Identifier | `3440` | `3440` |
| Sequence number | `1` | `1` |

## Observations

- **Source and destination addresses:** They swap between request and reply (`10.10.1.1 > 10.10.1.2` on Echo Request vs. `10.10.1.2 > 10.10.1.1` on Echo Reply).
- **ICMP type values:** Echo Request uses type `8` and Echo Reply uses type `0` (both with code `0`, and matching ICMP identifier `3440` and sequence `1`).
- **IPv4 protocol field:** The IPv4 protocol number is `1` (`proto ICMP (1)`), indicating that the encapsulated payload is ICMP.
- **TTL changes:** TTL stayed `64` in both directions on the direct `veth` link because there was no intermediate router hop between `ns1` and `ns2` (in contrast to `ttl=63` observed when routing across `ns-router`).
