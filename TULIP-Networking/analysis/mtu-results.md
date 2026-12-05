# MTU experiment – results

Configured MTU: **1200 bytes** on `veth-ns1` and `veth-ns2`

For ordinary IPv4 ICMP echo packets without IP options:

`maximum payload = MTU - 20-byte IPv4 header - 8-byte ICMP header`

`1200 - 20 - 8 = 1172 bytes`

| Ping payload | Expected result | Actual output / result |
|---:|---|---|
| 1172 bytes | Fits exactly in 1200-byte IP packet | Succeeded (`1172(1200) bytes of data`, `3 packets transmitted, 3 received, 0% packet loss`, `ttl=64`) |
| 1173 bytes | Exceeds MTU with DF set | Failed locally with `ping: sendmsg: Message too long` (`3 packets transmitted, 0 received, +3 errors, 100% packet loss`) |

## Explanation

With `-M do` (Don't Fragment) set, a `1173`-byte ICMP payload requires a `1201`-byte IPv4 packet (`1173 + 20 + 8 = 1201`), which exceeds the `1200`-byte MTU on `veth-ns1`. Because fragmentation is disallowed (`DF`), the local kernel rejects sending the packet with `ping: sendmsg: Message too long` rather than fragmenting it. A `1172`-byte payload produces a `1200`-byte IPv4 packet (`1172 + 20 + 8 = 1200`), fitting within the MTU with `0%` packet loss.

Interface MTU on `veth-ns1` and `veth-ns2` was restored to `1500` after testing.
