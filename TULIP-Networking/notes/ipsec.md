# IPsec – learning notes

## What IPsec provides

IPsec is a suite of protocols that protects IP traffic at the network layer.
Depending on the selected protocol and mode, it can provide confidentiality,
integrity, data-origin authentication and replay protection.

## AH and ESP

- **AH (Authentication Header):** provides integrity, data-origin
  authentication and anti-replay protection. It does not encrypt the payload,
  so it does not provide confidentiality. Because AH authenticates portions of
  the IP header, it is generally difficult to use with address translation.
- **ESP (Encapsulating Security Payload):** can provide encryption
  (confidentiality), integrity, data-origin authentication and anti-replay
  protection. The exact services depend on the negotiated algorithms and
  configuration. ESP is the commonly deployed IPsec protocol.

## Transport mode and tunnel mode

- **Transport mode:** protects the IP packet's transport-layer payload while
  retaining the original IP header as the packet's outer header. It is commonly
  used host-to-host.
- **Tunnel mode:** protects an entire original IP packet and adds a new outer
  IP header. It is commonly used between security gateways or VPN endpoints.

## Security Association (SA)

An SA is a one-way logical relationship that defines how traffic is protected.
It includes parameters such as the IPsec protocol (AH or ESP), mode, algorithms,
keys, lifetime, sequence-number state and anti-replay information.

Because an SA is unidirectional, two-way communication normally requires at
least two SAs, one for each direction.

## SPI

The **Security Parameters Index (SPI)** is a 32-bit value carried in the AH or
ESP header. Together with the destination IP address and security protocol, it
helps the receiver identify the SA to apply to an incoming packet. The SPI is
not the encryption key.

## IKEv2

IKEv2 (Internet Key Exchange version 2) negotiates, authenticates and manages
the keys and SAs used by IPsec. The exchange names in this exercise are:

1. **IKE_SA_INIT:** peers negotiate cryptographic algorithms, exchange
   Diffie–Hellman values and nonces, and establish keying material for the IKE
   SA. It also supports NAT detection.
2. **IKE_AUTH:** peers authenticate each other (for example, with certificates
   or a pre-shared key) and establish the first Child SA used to protect data.
3. **CREATE_CHILD_SA:** creates additional Child SAs or rekeys existing Child
   SAs; it can also rekey the IKE SA.

An **IKE SA** protects IKE control messages. A **Child SA** carries the
negotiated IPsec traffic protection parameters (normally ESP).

## ESP packet fields to recognise (RFC 4303)

At a high level, the ESP packet contains:
- SPI
- Sequence Number
- Payload Data
- Padding
- Pad Length
- Next Header
- Authentication Data / Integrity Check Value (when configured)

The SPI identifies the SA; the sequence number supports anti-replay processing.
Padding can help meet block-size or traffic-flow confidentiality requirements.
The Next Header field identifies the type of encapsulated payload.

## Quick comparison

| Concept | Main purpose |
|---|---|
| AH | Integrity, origin authentication, anti-replay; no encryption |
| ESP | Encryption and optionally integrity/authentication and anti-replay |
| SA | One-way set of traffic-protection parameters |
| SPI | Identifies the SA for an incoming AH/ESP packet |
| IKE_SA_INIT | Algorithm negotiation and initial key establishment |
| IKE_AUTH | Peer authentication and first Child SA establishment |
| CREATE_CHILD_SA | Create/rekey Child SAs or rekey IKE SA |

## References

- RFC 4301 – Security Architecture for the Internet Protocol
- RFC 4303 – IP Encapsulating Security Payload (ESP)
- RFC 7296 – Internet Key Exchange Protocol Version 2 (IKEv2)

The RFCs are the normative references if a video or secondary article differs.
