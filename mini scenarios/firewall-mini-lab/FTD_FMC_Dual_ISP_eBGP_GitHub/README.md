# Cisco FTD/FMC Dual-ISP eBGP Lab

**Project:** `FTD-FMC-DUAL-ISP-EBGP`  
**Management:** Cisco Secure Firewall Management Center (FMC) 7.3  
**Firewall:** One routed-mode FTD, managed by FMC  
**Routing:** Existing OSPF Area 0 remains enabled; eBGP is added alongside it  
**License context:** Essentials is active. This lab uses routing functionality; it does not require the IPS/Threat subscription.

> **Lab-only project.** The AS numbers and addresses are private/documentation values for an isolated training topology. Do not copy these settings into a production network without an architecture and change review.

---

## 1. Purpose and learning objectives

This lab adds eBGP to the existing FTD–R6–R9–R10 topology used in the OSPF/ECMP exercise. It demonstrates how a firewall can run OSPF and BGP at the same time, how BGP neighbors establish, how prefixes are advertised across autonomous systems, and how FTD chooses between routes learned from two upstream routers.

By the end, you should be able to:

1. Explain the difference between an IGP (OSPF) and an EGP (eBGP).
2. Explain why OSPF and BGP can run over the same routed interface without protocol conflict.
3. Configure eBGP on R6, R9 and R10.
4. Configure the FTD BGP process and two directly connected eBGP neighbors in FMC.
5. Originate R9 Loopback0 (`198.51.100.1/32`) into BGP.
6. Verify BGP sessions, received paths, AS_PATH, best path and the installed route.
7. Compare eBGP administrative distance with OSPF administrative distance.
8. Influence FTD's path selection with Local Preference using per-neighbor inbound route maps (optional advanced exercise).
9. Test BGP neighbor failure and recovery without removing OSPF.
10. Optionally advertise the three internal FTD VLAN networks through BGP after the basic peer-and-prefix lab works.

## 2. Important design principles

- **Keep OSPF enabled.** OSPF Process 1 on FTD and OSPF on R6/R9/R10 remain in place. Do not remove OSPF for this lab.
- **Do not redistribute OSPF into BGP in the initial exercise.** R9 originates only its Loopback0 prefix. This keeps the first BGP test simple and avoids uncontrolled route feedback.
- **Do not change NAT to establish BGP.** The BGP peers use the directly connected outside interface addresses. The existing PAT rules for inside VLAN source networks should not match these router-to-router BGP control-plane sessions.
- **Do not change the OSPF ECMP Traffic Zone.** OSPF ECMP and BGP multipath are separate features.
- **Do not assume BGP will install both paths.** FTD uses one best BGP path by default. It can retain multiple valid paths in the BGP table while installing one best path in the routing table.
- **Equal AS_PATH length is not enough for BGP multipath.** The required path attributes must meet the BGP multipath rules. Our two routes have different AS sequences (`65010 65030` and `65020 65030`), so treat BGP multipath as a separate optional experiment and verify eligibility on the exact software build.
- The FTD-to-R10 link is **192.168.2.0/30**, with **FTD = 192.168.2.2** and **R10 = 192.168.2.1**. This follows the actual FTD interface output reported in the lab.

## 3. Topology

```mermaid
flowchart TB
    PC[Corporate / Guest / Server VLANs\n10.10.10.0/24\n10.20.20.0/24\n10.30.30.0/24]
    FTD[FTD / FMC managed\nAS 65001\nRID 10.255.255.1]
    R6[R6 / ISP1\nAS 65010\nRID 10.255.255.6]
    R10[R10 / ISP2\nAS 65020\nRID 10.255.255.10]
    R9[R9 / Remote router\nAS 65030\nRID 10.255.255.9]
    LO[Loopback0\n198.51.100.1/32]
    PC --> FTD
    FTD <-->|192.168.1.0/24\nFTD .2 / R6 .1| R6
    FTD <-->|192.168.2.0/30\nFTD .2 / R10 .1| R10
    R6 <-->|172.16.12.0/30\nR6 .1 / R9 .2| R9
    R10 <-->|172.16.29.0/30\nR10 .1 / R9 .2| R9
    R9 --> LO
```

The topology has four routers/Layer-3 devices for BGP purposes: FTD, R6, R10 and R9. FTD peers directly with R6 and R10. R6 and R10 each peer directly with R9. FTD does **not** peer directly with R9.

## 4. Addressing and AS plan

See [`01-topology-and-addressing/IP-ADDRESSING.md`](01-topology-and-addressing/IP-ADDRESSING.md) for the full table.

| Device | Interface | Address | AS | BGP Router ID |
|---|---|---:|---:|---:|
| FTD | G0/1 / `NEW-ISP1-TO-FTD` | 192.168.1.2/24 | 65001 | 10.255.255.1 |
| R6 | Ethernet0/0 | 192.168.1.1/24 | 65010 | 10.255.255.6 |
| FTD | G0/2 / `NEW-ISP2-TO-FTD` | 192.168.2.2/30 | 65001 | 10.255.255.1 |
| R10 | Ethernet0/0 | 192.168.2.1/30 | 65020 | 10.255.255.10 |
| R6 | Ethernet0/1 | 172.16.12.1/30 | 65010 | 10.255.255.6 |
| R9 | Ethernet0/0 | 172.16.12.2/30 | 65030 | 10.255.255.9 |
| R10 | Ethernet0/1 | 172.16.29.1/30 | 65020 | 10.255.255.10 |
| R9 | Interface toward R10 | 172.16.29.2/30 | 65030 | 10.255.255.9 |
| R9 | Loopback0 | 198.51.100.1/32 | 65030 | 10.255.255.9 |

**Confirm the exact R9 interface name toward R10 in your running configuration.** It was not established in the conversation, so the router configuration file uses a placeholder instead of inventing an interface number.

### Existing FTD VLAN interfaces (preserve)

| FTD interface | Network | Gateway | Security zone |
|---|---|---|---|
| G0/0.10 | 10.10.10.0/24 | 10.10.10.1 | CORPORATE-ZONE |
| G0/0.20 | 10.20.20.0/24 | 10.20.20.1 | GUEST-ZONE (use exact current FMC label) |
| G0/0.30 | 10.30.30.0/24 | 10.30.30.1 | SERVER-ZONE (use exact current FMC label) |

### Existing FTD outside interfaces (preserve exact labels)

| Interface | Address | FTD interface name | Security zone |
|---|---|---|---|
| G0/1 | 192.168.1.2/24 | NEW-ISP1-TO-FTD | OUTSIDE-ZONE-FTD1 |
| G0/2 | 192.168.2.2/30 | NEW-ISP2-TO-FTD | OUTSIDE2-ZONE |

## 5. BGP neighbor matrix

| Local device | Local AS | Neighbor address | Remote device | Remote AS |
|---|---:|---:|---|---:|
| FTD | 65001 | 192.168.1.1 | R6 | 65010 |
| FTD | 65001 | 192.168.2.1 | R10 | 65020 |
| R6 | 65010 | 172.16.12.2 | R9 | 65030 |
| R6 | 65010 | 192.168.1.2 | FTD | 65001 |
| R10 | 65020 | 172.16.29.2 | R9 | 65030 |
| R10 | 65020 | 192.168.2.2 | FTD | 65001 |
| R9 | 65030 | 172.16.12.1 | R6 | 65010 |
| R9 | 65030 | 172.16.29.1 | R10 | 65020 |

All peers in this design are directly connected on their respective transit links. Do not enable eBGP multihop or disable direct connection verification for these peers.

## 6. Recommended workflow (do not skip stages)

1. Inventory interfaces and save current configurations.
2. Confirm all four routed links are up/up and the peer IPs are pingable where appropriate.
3. Configure/verify BGP on R9, then R6, then R10.
4. Enable BGP on FTD in FMC, AS 65001, router ID 10.255.255.1.
5. Add FTD's two IPv4 BGP neighbors in Global.
6. Deploy the FTD change.
7. Verify all six BGP sessions are Established (two on each router, and two on FTD; R9 also has two).
8. Verify R9 advertises only `198.51.100.1/32` initially.
9. Verify FTD receives the prefix from R6 and R10, inspect both AS_PATHs, and identify the selected best path.
10. Compare the selected BGP route with the pre-existing OSPF route.
11. Perform a controlled BGP-neighbor shutdown test and restore the neighbor.
12. Optional: use FMC BGP Networks to advertise selected connected VLAN prefixes after confirming a return-route plan.
13. Optional: use inbound route maps and Local Preference to deliberately prefer ISP1 or ISP2.

Detailed procedures are in folders 02, 03 and 04.

## 7. What success looks like

- R9 has two BGP neighbors in `Established` state (R6 and R10).
- R6 has two BGP neighbors in `Established` state (R9 and FTD).
- R10 has two BGP neighbors in `Established` state (R9 and FTD).
- FTD has two BGP neighbors in `Established` state (R6 and R10).
- R9 originates `198.51.100.1/32`.
- FTD's BGP table can show two valid paths for `198.51.100.1/32`, one through each upstream, while only one is selected as best by default.
- FTD's main routing table normally prefers the eBGP route (default AD 20) over the same prefix learned through OSPF (default AD 110), provided the eBGP path is valid and installed.

## 8. What this lab deliberately does not do initially

- It does not remove OSPF.
- It does not remove or disable the three PAT rules.
- It does not redistribute OSPF into BGP.
- It does not advertise all FTD connected networks into BGP initially.
- It does not assume BGP multipath will install both paths merely because the AS_PATH lengths match.
- It does not change security zones or ECMP-WAN-PATHS.

## 9. Screenshot plan

Add your own screenshots under `05-evidence-and-screenshots/images/`. The checklist identifies the recommended images and suggested filenames. No screenshots are included because the project is designed for your own lab evidence.

## 10. Official documentation

See [`REFERENCES.md`](REFERENCES.md) for Cisco FMC 7.3 BGP documentation, command references, BGP multipath guidance and licensing references.
