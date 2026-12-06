# GRE over IPsec using IKEv2 – Cisco Two-Router Lab

This repository documents a GRE tunnel protected by IPsec using IKEv2.

**Verified so far:** The supplied `show crypto ikev2 sa` output showed status `READY`. The supplied `show crypto ipsec sa` output identified protected protocol 47 (GRE), showed encryption/decryption counters, and reported zero send/receive errors.

**Not yet verified in the conversation:** Tunnel0 operational state, tunnel endpoint pings, OSPF adjacency, learned LAN routes, and end-to-end LAN-to-LAN traffic. These remain marked as pending.

## Topology roles

- R1 Ethernet0/1: LAN.
- R1 Ethernet0/0: underlay connection to R2 Ethernet0/0.
- R2 Ethernet0/0: underlay connection to R1 Ethernet0/0.
- R2 Ethernet0/1: LAN.
- GRE Tunnel0 protected by an IPsec profile.
- OSPF process 10, area 0, is included as the proposed routing stage.

## Example addressing plan

The underlay peer addresses are grounded in the supplied crypto command outputs. The LAN and tunnel addresses below were the example values in the earlier proposed configuration; verify them against your actual lab before applying.

| Device/interface | Example address | Function |
|---|---|---|
| R1 Ethernet0/0 | 172.16.12.1/30 | Underlay |
| R2 Ethernet0/0 | 172.16.12.2/30 | Underlay |
| R1 Ethernet0/1 | 192.168.10.1/24 | LAN 1 |
| R2 Ethernet0/1 | 192.168.20.1/24 | LAN 2 |
| R1 Tunnel0 | 10.10.10.1/30 | GRE |
| R2 Tunnel0 | 10.10.10.2/30 | GRE |

Check `show ip interface brief` and `show version` first. Adapt interface names, addresses, CLI syntax and algorithms to the actual IOS/IOS XE image.

## Verified results

### IKEv2 SA
The supplied output showed:
- Local peer: `172.16.12.2/500`
- Remote peer: `172.16.12.1/500`
- Status: `READY`
- Encryption: AES-CBC, 256-bit
- PRF and integrity/hash: SHA256
- DH group: 14
- Authentication: PSK

This confirms an IKEv2 SA was established at the time of the command.

### IPsec SA
The supplied output on the router with local crypto endpoint `172.16.12.1` showed:
- Remote crypto endpoint: `172.16.12.2`
- Protected protocol: `47` (GRE)
- 35 packets encapsulated/encrypted
- 34 packets decapsulated/decrypted
- Zero reported send and receive errors

This confirms that GRE packets were being processed by IPsec in both directions at the time of the command.

## Remaining verification checklist

- [ ] `show interface Tunnel0` reports `up/up` on both routers.
- [ ] R1 can ping `10.10.10.2` sourced from `10.10.10.1`.
- [ ] R2 can ping `10.10.10.1` sourced from `10.10.10.2`.
- [ ] OSPF neighbor reaches `FULL`.
- [ ] R1 learns LAN 2 route and R2 learns LAN 1 route.
- [ ] Host-to-host communication across the two LANs succeeds, if test hosts are configured.

## Repository folders

- `01_Topology_and_Addressing/` – logical topology and addressing.
- `02_Router_Configurations/` – example R1 and R2 configurations.
- `03_Verification/` – verification commands and observed results.
- `04_Concepts_and_Troubleshooting/` – explanations and troubleshooting.
- `05_Screenshots/` – add your own EVE/GNS3 and CLI screenshots.

## Security note

The key placeholder in the configuration files is not a production credential. Replace it with a unique lab secret on both routers. Never commit real PSKs, passwords, private keys or confidential device configurations to a public GitHub repository.

## Suggested repository description

**GRE over IPsec using IKEv2 – Cisco Two-Router Lab**

Implementation and verification of a GRE tunnel protected by IPsec, including IKEv2 proposal/policy/keyring/profile, IPsec transform-set/profile, GRE Tunnel0, and OSPF routing. Current evidence confirms IKEv2 `READY` and GRE packet encryption/decryption; tunnel and routing verification remain documented as next steps.
