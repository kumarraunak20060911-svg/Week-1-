# Experiment 1: Linux Network Namespaces and Veth Pair

**Objective:** Establish communication between two isolated Linux network namespaces.

**Configuration:**
- Namespace 1: ns1
- Namespace 2: ns2
- IP address of ns1: 10.10.1.1/24
- IP address of ns2: 10.10.1.2/24
- Connection: Virtual Ethernet (veth) pair

**Procedure:**
1. Created two network namespaces.
2. Created a virtual Ethernet pair.
3. Assigned each veth interface to a separate namespace.
4. Configured IPv4 addresses.
5. Enabled loopback and veth interfaces.
6. Tested connectivity using ping.

**Results:**
- Packets transmitted: 4
- Packets received: 4
- Packet loss: 0%
- Average round-trip time: 0.048 ms

**Conclusion:** Successful communication was established between two isolated Linux network namespaces using a veth pair.
