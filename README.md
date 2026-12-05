# Week 1 - Linux Virtual Networking & Packet Analysis

A hands-on Linux networking lab built with network namespaces, `veth` pairs, static routing, `tcpdump`, and MTU/fragmentation testing on Ubuntu / WSL2.

## Repository Structure

- `README.md` - Lab overview and commands
- `.gitignore` - Git ignore rules
- `scripts/setup_two_ns.sh` - Creates 2 namespaces connected by a `veth` pair
- `scripts/setup_router.sh` - Creates 3 namespaces with a middle router
- `scripts/capture_icmp.sh` - Captures ICMP ping packets with `tcpdump`
- `scripts/mtu_test.sh` - Tests MTU 1200 limits with Don't Fragment (`DF`)
- `scripts/cleanup.sh` - Removes all lab namespaces
- `captures/icmp_two_ns.pcap` - Captured ICMP traffic
- `analysis/packet-analysis.md` - IPv4 and ICMP header observations
- `analysis/mtu-results.md` - MTU 1172 vs. 1173 byte payload results

## Prerequisites

```bash
sudo apt update
sudo apt install -y iproute2 iputils-ping tcpdump wireshark
chmod +x scripts/*.sh
EQF
