# TULIP – Linux Networking, Packet Capture & IPsec

A reproducible Linux networking lab using network namespaces, veth pairs, routing,
`tcpdump`, Wireshark and an MTU/DF-bit experiment.

> Run on Ubuntu or Ubuntu under WSL2. The networking scripts require `iproute2`,
> `iputils-ping`, `tcpdump` and `sudo` privileges. Wireshark is optional for
> command-line setup but is used for graphical packet inspection.

## Repository contents

```text
TULIP-Networking/
├── README.md
├── scripts/
│   ├── setup_two_ns.sh
│   ├── setup_router.sh
│   ├── capture_icmp.sh
│   ├── mtu_test.sh
│   └── cleanup.sh
├── captures/       # Put generated .pcap files here
├── analysis/       # Packet analysis and screenshots
└── notes/
    └── ipsec.md
```

## 0. Install prerequisites

```bash
sudo apt update
sudo apt install -y iproute2 iputils-ping tcpdump wireshark
```

Check the tools:

```bash
ip -V
ping -V
tcpdump --version
```

If prompted about allowing non-superusers to capture packets in Wireshark, it is
fine to choose **No** and launch Wireshark with an appropriate capture method;
the lab's `tcpdump` commands use `sudo`.

## 1. Two namespaces connected by a veth pair

The first topology is:

```text
ns1                                  ns2
10.10.1.1/24                         10.10.1.2/24
   veth-ns1  <------ veth pair ------>  veth-ns2
```

Create it:

```bash
chmod +x scripts/*.sh
sudo ./scripts/setup_two_ns.sh
```

Test connectivity:

```bash
sudo ip netns exec ns1 ping -c 4 10.10.1.2
sudo ip netns exec ns2 ping -c 4 10.10.1.1
```

Inspect the namespaces and interfaces:

```bash
sudo ip netns list
sudo ip -n ns1 addr
sudo ip -n ns2 addr
sudo ip -n ns1 route
```

Expected result: four replies (unless the environment blocks network namespaces).
The two namespaces are isolated network stacks; the veth pair acts like a
virtual cable between them.

## 2. Three namespaces with a router in the middle

The second topology is:

```text
ns-left                         ns-router                         ns-right
10.10.1.1/24 -- 10.10.1.254/24  10.10.2.254/24 -- 10.10.2.2/24
```

Create it:

```bash
sudo ./scripts/setup_router.sh
```

Test end-to-end routing:

```bash
sudo ip netns exec ns-left ping -c 4 10.10.2.2
sudo ip netns exec ns-right ping -c 4 10.10.1.1
```

Inspect routes and forwarding:

```bash
sudo ip -n ns-left route
sudo ip -n ns-router route
sudo ip netns exec ns-router sysctl net.ipv4.ip_forward
```

Expected result: the router reports `net.ipv4.ip_forward = 1`, and the two end
namespaces can ping across the router.

## 3. Capture ICMP traffic

With the two-namespace topology running, execute:

```bash
sudo ./scripts/capture_icmp.sh
```

The script captures ICMP on `ns1` and then generates ping traffic. The output
file is `captures/icmp_two_ns.pcap`.

Open it in Wireshark:

```bash
wireshark captures/icmp_two_ns.pcap
```

Useful Wireshark display filters:

| Filter | Purpose |
|---|---|
| `icmp` | All ICMP packets |
| `icmp.type == 8` | Echo requests |
| `icmp.type == 0` | Echo replies |
| `ip.addr == 10.10.1.2` | Packets involving ns2 |
| `ip.src == 10.10.1.1` | Packets sent by ns1 |

In a packet, expand **Internet Protocol Version 4** and **Internet Control
Message Protocol**. Record the source/destination IP, protocol number, TTL,
total length, ICMP type, code, identifier and sequence number in
`analysis/packet-analysis.md`.

You can also inspect a capture from the terminal:

```bash
tcpdump -nn -vv -r captures/icmp_two_ns.pcap
```

## 4. MTU and oversized packets

Run this while the two-namespace topology is active:

```bash
sudo ./scripts/mtu_test.sh
```

The script lowers the MTU on both ends of the veth link to 1200 and tests
IPv4 ICMP echo requests with the Don't Fragment (DF) bit set.

For IPv4 without IP options:
- IPv4 header = 20 bytes
- ICMP header = 8 bytes
- Maximum ping payload at MTU 1200 = 1200 - 20 - 8 = **1172 bytes**

Compare:

```bash
sudo ip netns exec ns1 ping -4 -M do -s 1172 -c 3 10.10.1.2
sudo ip netns exec ns1 ping -4 -M do -s 1173 -c 3 10.10.1.2
```

The 1172-byte payload should fit exactly in a 1200-byte IPv4 packet. The
1173-byte payload should fail locally or report that the message is too long.
Exact wording varies by Linux version. Restore MTU 1500 afterwards:

```bash
sudo ip -n ns1 link set veth-ns1 mtu 1500
sudo ip -n ns2 link set veth-ns2 mtu 1500
```

Record the observed output in `analysis/mtu-results.md`. The DF bit prevents
IPv4 fragmentation; an oversized packet is dropped rather than fragmented.

## 5. Cleanup

Remove all lab namespaces:

```bash
sudo ./scripts/cleanup.sh
```

This removes `ns1`, `ns2`, `ns-left`, `ns-router` and `ns-right`.

## 6. IPsec learning

Read [`notes/ipsec.md`](notes/ipsec.md). The requested learning outcome is to
explain AH, ESP, tunnel mode, Security Associations (SAs), SPIs, and the
IKEv2 exchanges `IKE_SA_INIT`, `IKE_AUTH` and `CREATE_CHILD_SA`.

This repository documents the IPsec concepts; it does not claim that an
IPsec tunnel was configured unless you add and verify that practical extension.

## Evidence checklist

- [ ] `setup_two_ns.sh` creates ns1/ns2 and ping succeeds.
- [ ] `setup_router.sh` creates the three-namespace routed topology.
- [ ] Router IPv4 forwarding is enabled and end-to-end ping succeeds.
- [ ] `icmp_two_ns.pcap` exists and opens in Wireshark.
- [ ] Packet analysis records IP and ICMP header fields.
- [ ] MTU test records the successful and failing payload sizes.
- [ ] IPsec notes explain all requested terms and IKEv2 exchanges.
- [ ] Cleanup script removes the lab.
- [ ] Add terminal/Wireshark screenshots under `analysis/screenshots/`.
- [ ] Commit the completed work and add the repository URL to the task tracker.

## Troubleshooting

- **`Operation not permitted`:** run the scripts with `sudo`; check that the
  Linux environment supports network namespaces.
- **Namespace already exists:** run `sudo ./scripts/cleanup.sh`, then retry.
- **No ping replies:** inspect `ip -n <namespace> addr`, routes, link state and
  router forwarding.
- **WSL limitations:** use a current WSL2 Ubuntu distribution. If namespace or
  packet-capture operations are restricted, use a full Ubuntu VM with sudo.
- **No capture file:** make sure `tcpdump` is installed and the `captures/`
  directory is writable by the invoking user.
