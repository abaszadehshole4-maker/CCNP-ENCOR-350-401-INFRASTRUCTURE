# Cisco FTD/FMC OSPF + ECMP Dual-ISP Lab

A practical, step-by-step lab documenting OSPF Area 0 across an FTD firewall and three routers, followed by Equal-Cost Multi-Path (ECMP) across two FTD outside interfaces.

> **Scope:** This repository covers the OSPF/ECMP scenario only. BGP was discussed later as a separate exercise and is not required for the OSPF/ECMP configuration documented here.

## Learning objectives

By completing this lab, you should be able to:

1. Explain why a firewall can participate in dynamic routing while continuing to enforce Access Control Policy (ACP).
2. Configure OSPF Area 0 on FTD through FMC and on IOS routers through the CLI.
3. Establish and verify OSPF adjacencies across two ISP paths.
4. Advertise a remote loopback address and understand OSPF route metrics.
5. Calculate equal path costs and explain why equal OSPF cost alone is not enough to use multiple FTD egress interfaces.
6. Configure an ECMP Traffic Zone in FTD's Global virtual router.
7. Verify that FTD installs equal-cost routes and understand flow-based load sharing.
8. Test path failure and recovery in a controlled lab.
9. Optionally redistribute only the three internal VLAN networks from FTD into OSPF, using a Prefix List and Route Map.
10. Preserve the existing NAT, ACP, interface and routing configuration while testing.

## Current lab status and evidence standard

The configuration details below are drawn from the lab values reported during the exercise. Treat the following as confirmed by the operator:

- FTD G0/1 to R6 Ethernet0/0 uses `192.168.1.0/24`.
- FTD G0/2 to R10 Ethernet0/0 uses `192.168.2.0/30`.
- R6 to R9 uses `172.16.12.0/30`.
- R10 to R9 uses `172.16.29.0/30`.
- R9 Loopback0 is `198.51.100.1/32`.
- OSPF neighbors from FTD to R6 and from FTD to R10 were reported FULL; R6-R9 and R10-R9 were also reported FULL.
- FTD OSPF interface costs on both ISP-facing interfaces were reported as 10.
- FTD initially displayed the R9 loopback route via R6 with OSPF metric 21 and traffic-share count 1.
- R10 reported an OSPF metric of 11 toward the R9 loopback. With FTD's second-link cost of 10, the expected end-to-end metric via R10 is also 21.
- An ECMP Traffic Zone named `ECMP-WAN-PATHS` was reported to exist and contain `NEW-ISP1-TO-FTD` and `NEW-ISP2-TO-FTD`.

**Do not claim ECMP is operational solely because the zone exists or both neighbors are FULL.** Capture the final `show route 198.51.100.1` output showing both next hops (and, where displayed, traffic-share count 2) as proof of the installed multipath route. Add that screenshot in folder `05-screenshots-and-evidence`.

## Topology

```mermaid
flowchart TD
    FTD[FTD / FMC managed\nGlobal virtual router\nRouter ID 10.255.255.1]
    R6[R6 / ISP1\nAS not needed for OSPF\nRouter ID 10.255.255.6]
    R10[R10 / ISP2\nRouter ID 10.255.255.10]
    R9[R9 / Remote router\nRouter ID 10.255.255.9]
    LOOP[Loopback0\n198.51.100.1/32]
    FTD -- G0/1 192.168.1.2/24\nR6 E0/0 192.168.1.1/24 --> R6
    FTD -- G0/2 192.168.2.2/30\nR10 E0/0 192.168.2.1/30 --> R10
    R6 -- E0/1 172.16.12.1/30\nR9 E0/0 172.16.12.2/30 --> R9
    R10 -- E0/1 172.16.29.1/30\nR9 R10-facing interface 172.16.29.2/30 --> R9
    R9 --> LOOP
```

The exact R9 interface name used for the R10-facing `172.16.29.2/30` link was not provided in the conversation. This repository intentionally uses a placeholder rather than inventing an interface number.

## Addressing plan

| Device | Interface | Address | Purpose |
|---|---|---:|---|
| FTD | G0/1, logical name `NEW-ISP1-TO-FTD` | `192.168.1.2/24` | Path 1 to R6 |
| R6 | Ethernet0/0 | `192.168.1.1/24` | FTD-facing link |
| R6 | Ethernet0/1 | `172.16.12.1/30` | R6-R9 transit |
| R9 | Ethernet0/0 | `172.16.12.2/30` | R6-facing transit |
| FTD | G0/2, logical name `NEW-ISP2-TO-FTD` | `192.168.2.2/30` | Path 2 to R10 |
| R10 | Ethernet0/0 | `192.168.2.1/30` | FTD-facing link |
| R10 | Ethernet0/1 | `172.16.29.1/30` | R10-R9 transit |
| R9 | `<R9-interface-to-R10>` | `172.16.29.2/30` | R10-facing transit |
| R9 | Loopback0 | `198.51.100.1/32` | Remote test destination |
| FTD | G0/0.10 | `10.10.10.1/24` | Corporate VLAN 10 gateway |
| FTD | G0/0.20 | `10.20.20.1/24` | Guest VLAN 20 gateway |
| FTD | G0/0.30 | `10.30.30.1/24` | Server VLAN 30 gateway |

**Important mask distinction:** FTD-to-R6 is `192.168.1.0/24`. R6-to-R9 is `172.16.12.0/30`. FTD-to-R10 is `192.168.2.0/30`. R10-to-R9 is `172.16.29.0/30`.

## OSPF design

- FTD OSPF process: `1` (process ID is locally significant on FTD).
- IOS router OSPF process: `10` on R6, R9 and R10 (process ID is locally significant on each router).
- Area: `0` on every link in this lab.
- Router IDs: FTD `10.255.255.1`; R6 `10.255.255.6`; R9 `10.255.255.9`; R10 `10.255.255.10`.
- FTD OSPF-facing interfaces: `NEW-ISP1-TO-FTD` and `NEW-ISP2-TO-FTD`.

## Folder guide

| Folder | Contents |
|---|---|
| `01-topology-and-addressing` | Topology, interface mapping, IP plan, and design assumptions |
| `02-router-configurations` | R6, R9, and R10 IOS OSPF configuration templates and verification |
| `03-ftd-fmc-configuration` | FMC OSPF setup, Prefix List/Route Map redistribution, ECMP Traffic Zone and NAT precautions |
| `04-verification-and-failover` | CLI command reference, expected outputs, tests, failure simulation and recovery |
| `05-screenshots-and-evidence` | Photo/screenshot checklist and naming convention; add your own screenshots here |

## Recommended execution sequence

1. Confirm all interface IPs and link states.
2. Configure OSPF on R6, R9 and R10.
3. Configure OSPF Process 1 on FTD for the two outside transit networks in Area 0.
4. Verify all four expected OSPF adjacencies are FULL.
5. Verify the R9 loopback route is learned by FTD.
6. Compare OSPF cost through R6 and R10.
7. Create or inspect the existing ECMP Traffic Zone `ECMP-WAN-PATHS` in FTD Global; it should contain the two ISP-facing interfaces.
8. Save and deploy; verify that FTD installs both equal-cost next hops.
9. Test several independent traffic flows to observe hash-based load distribution.
10. Test one-link failure and restoration in the lab.
11. Optionally advertise the three FTD VLAN networks using controlled connected-route redistribution.
12. Only after return routes are verified, test with PAT disabled if the goal is routing without address translation.

## Important operational cautions

- Do not delete the working NAT policy or NAT rules. Disable the three Dynamic PAT rules temporarily only after OSPF return routes are verified, then re-enable them when the routing-only test is complete.
- Do not remove the pre-existing R6 static route to Corporate VLAN 10 until R6 and R9 demonstrably learn the corresponding OSPF route. A static route can mask whether OSPF has actually supplied the route.
- The three PAT rules previously mapped Corporate, Guest and Server source networks to `192.168.1.2`. That is the existing lab configuration, not proof that all three rules had operational hits. Guest and Server rules had zero hits at the time of troubleshooting.
- ECMP Traffic Zone is not a Security Zone. Preserve the security-zone assignments: `OUTSIDE-ZONE-FTD1` on the first ISP interface and `OUTSIDE2-ZONE` on the second, unless you deliberately redesign ACP policy.
- FMC reported that each interface may belong to only one ECMP zone. The duplicate-assignment error was resolved by inspecting the existing `ECMP-WAN-PATHS` zone rather than adding the interfaces a second time.
- A single ping/flow may remain on one ECMP path because load sharing is hash-based; do not expect individual packets of one flow to alternate between ISP1 and ISP2.
- Existing BGP configuration may have been started after this OSPF/ECMP work. If BGP is active and advertises the same `198.51.100.1/32`, its route can be selected over OSPF because eBGP has a lower default administrative distance. For a clean OSPF-only proof, verify whether BGP is active and keep the protocols' advertised prefixes distinct or temporarily withdraw the BGP advertisement in a controlled way. Do not delete BGP configuration casually.
- Do not confuse management routing with the data-plane Global virtual router.

## Official references

See [`REFERENCES.md`](REFERENCES.md) for Cisco FMC/FTD 7.3 documentation on OSPF, ECMP, route maps, and prefix lists.
