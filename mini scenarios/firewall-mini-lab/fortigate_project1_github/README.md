# FortiGate Project 1 – Basic Firewall, Routing, Source NAT and Logging

**Platform:** FortiGate-VM64-KVM, FortiOS 7.0.15 build 0632, NAT/Route mode  
**Management method for this project:** EVE-NG console / FortiGate CLI  
**Status:** Core routing, policy, source-NAT and HTTP-deny logging evidence collected. HTTPS allow-log verification remains a follow-up test.

## Project objective

Build and verify a small routed LAN behind FortiGate. A Windows client sends traffic from a dedicated LAN adapter through FortiGate, and FortiGate applies firewall policies and source NAT before forwarding traffic to the VMware NAT network.

The project demonstrates:

1. WAN DHCP client and dynamically learned default gateway.
2. Connected and default routes.
3. A static LAN interface and a directly connected LAN route.
4. Reusable firewall address objects.
5. Stateful firewall policy matching and policy order.
6. Source NAT (SNAT) and reverse translation for return traffic.
7. Memory logging and forward-traffic log filters.
8. HTTP deny logging with policy ID 2.
9. CLI inspection and troubleshooting.

## What was actually verified

- FortiGate WAN `port1` received `192.168.110.143/24` by DHCP.
- FortiGate routing table showed default route via `192.168.110.2` on `port1` and connected routes for `192.168.110.0/24` and `192.168.129.0/24`.
- FortiGate LAN `port2` was reachable from PC01 at `192.168.129.10` using gateway `192.168.129.254`.
- A session-table entry showed source translation `192.168.129.10` to `192.168.110.143` and reverse translation for reply traffic, under policy ID 1.
- PC01 pinged `1.1.1.1` successfully (4 sent, 4 received, 0% loss in the reported test).
- `nslookup example.com` returned A and AAAA records after an initial two-second timeout.
- Two HTTP forward-traffic logs showed `action="deny"`, `policyid=2`, `policyname="BLOCK-PC01-HTTP"`, `dstport=80`, and `trandisp="noop"`.

**Not yet evidenced in the supplied results:** a successful HTTPS `curl` response and corresponding accept log under policy ID 1 after policy ID 2 was placed above it. The test procedure is documented in `03-Verification-and-Logs/https-allow-test.md`.

## Repository structure

| Folder | Contents |
|---|---|
| `01-Topology-and-Addressing` | Topology, nodes, interfaces and IP plan |
| `02-FortiGate-Configuration` | CLI configuration snippets, objects, policies and logging |
| `03-Verification-and-Logs` | Commands, observed results, sample HTTP deny logs and pending HTTPS test |
| `04-Troubleshooting-and-Next-Steps` | Explanations, known issues, troubleshooting and next lab priorities |
| `05-Screenshots` | Empty photo folder with a capture checklist for your screenshots |

## Important lab boundaries

- The existing VMware VMnet8 network is preserved.
- VMnet8: `192.168.110.0/24`, NAT gateway `192.168.110.2`, VMware DHCP server reported as `192.168.110.254`.
- EVE-NG VM network adapter 1 uses NAT/VMnet8; adapter 2 uses Custom VMnet1.
- VMnet1 is Host-only, `192.168.129.0/24`, with VMware DHCP disabled.
- EVE Cloud0 connects to FortiGate `port1`; EVE Cloud1 connects to FortiGate `port2`.
- Windows Client Ethernet0 remains the original VMnet8 adapter. Ethernet1 is the lab LAN adapter on VMnet1.
- The local `corp.local` Windows Server is not part of this basic firewall/NAT project. Do not change its network settings for this lab.
- This project is CLI-focused. The FortiGate GUI/TLS access issue was intentionally set aside and is not required for the exercises here.

## How to use this repository

1. Read the topology and IP plan first.
2. Review the CLI configuration snippets before entering commands.
3. Run only the verification commands appropriate to the current stage.
4. Add your screenshots to `05-Screenshots` using the suggested filenames.
5. Update the status in the README after you complete the HTTPS allow test.

## Safety note

These are lab configurations. Before adapting them to production, review interface names, routing, access policy, address objects, logging destination, administration access and security requirements. Do not expose FortiGate administrative services directly to the public Internet.
