# MTU experiment – results

Configured MTU: **1200 bytes**

For ordinary IPv4 ICMP echo packets without IP options:

`maximum payload = MTU - 20-byte IPv4 header - 8-byte ICMP header`

Therefore the calculated maximum payload is **1172 bytes**.

| Ping payload | Expected result | Actual output / result |
|---:|---|---|
| 1172 bytes | Fits exactly in 1200-byte IP packet | TODO |
| 1173 bytes | Exceeds MTU with DF set | TODO |

## Explanation

The `-M do` option requests that the packet not be fragmented. An IPv4 packet
larger than the outgoing interface MTU therefore cannot be sent as one packet.
Record the exact message printed by your Linux version and whether the failure
occurred locally or after a network response.

Restore the interface MTU to 1500 after the test.
