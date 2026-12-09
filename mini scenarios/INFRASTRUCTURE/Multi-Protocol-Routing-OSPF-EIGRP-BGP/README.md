# Enterprise Multi-Protocol Routing Lab

**OSPF Multi-Area + EIGRP + iBGP/eBGP + Controlled Route Redistribution**

A GitHub-ready EVE-NG lab that connects two enterprise routing domains through a BGP core. The project builds on the BGP segment already practiced with R2, R3, R7 and R8, then adds an OSPF multi-area domain on the R2 side and an EIGRP domain on the R3 side.

> **Important status note**
>
> - **Verified in the existing lab:** R2–R3 iBGP in AS 65001; R2–R7 eBGP to AS 65010; R3–R8 eBGP to AS 65020; R2/R3 loopbacks; R7 prefix `203.0.113.0/24`; R8 prefix `198.51.100.0/24` was configured and appeared as a local BGP route on R8.
> - **Proposed extension in this repository:** OSPF routers R1/R5 and EIGRP router R4, plus redistribution at R2 and R3. The proposed links, R1/R4/R5 interface names and LAN addresses must be checked against the actual EVE topology before applying the commands.
>
> This repository is a **configuration and learning plan**, not proof that the OSPF/EIGRP extension has already been installed. Follow the pre-checks before pasting any configuration.

## Scenario in one paragraph

An enterprise has an OSPF multi-area campus on one side and an EIGRP branch on the other. The two routing domains do not form OSPF or EIGRP adjacencies with each other. Instead, R2 and R3 form the AS 65001 BGP core: R2 exchanges external routes with AS 65010, and R3 exchanges external routes with AS 65020. R2 redistributes selected OSPF routes into BGP and BGP routes into OSPF. R3 performs the equivalent controlled exchange between EIGRP and BGP. This lets the OSPF campus, EIGRP branch and external autonomous systems learn the routes they need without running all three routing protocols everywhere.

## Five main learning objectives

1. **Build and interpret multi-area OSPF.** Establish Area 0 and Area 10, identify the ABR, inspect OSPF neighbors and the LSDB, and distinguish intra-area (`O`) from inter-area (`O IA`) routes.
2. **Build and interpret EIGRP.** Establish the EIGRP AS 100 adjacency, inspect neighbors and the topology table, and recognize internal (`D`) and external (`D EX`) routes.
3. **Operate an iBGP/eBGP core.** Maintain iBGP inside AS 65001 and eBGP to AS 65010/65020; interpret AS paths, next hops, best-path markers and prefix counts.
4. **Redistribute routes safely at protocol boundaries.** Exchange OSPF↔BGP at R2 and EIGRP↔BGP at R3. Use route-maps, prefix filters and route tags to reduce route feedback and prevent a route learned from one protocol from being injected back into its source domain.
5. **Prove end-to-end reachability and explain packet evidence.** Verify routing tables and ping/traceroute results across both IGP domains and both external ASes; capture OSPF, EIGRP and BGP packets in Wireshark.

## Five-folder layout

| Folder | What it contains |
|---|---|
| `00-START-HERE` | Scenario narrative, learning objectives, protocol roles, study sequence and key concepts. |
| `01-TOPOLOGY-AND-IP-PLAN` | Mermaid topology, device inventory, IP plan and route-propagation map. |
| `02-DEVICE-CONFIGURATIONS` | Pre-checks and per-router configuration files. |
| `03-VERIFICATION-AND-TROUBLESHOOTING` | Expected results, verification commands, test matrix and common troubleshooting paths. |
| `04-WIRESHARK-AND-EVIDENCE` | Display filters, capture locations and screenshot/evidence checklist. |

## Recommended order

1. Read the scenario and IP plan.
2. In EVE-NG, confirm device names, interface numbers, current IP addresses and links. Save the current running configurations.
3. Verify the **existing BGP core** before adding IGPs.
4. Build OSPF Area 0/Area 10: R1, R5 and R2.
5. Build EIGRP AS 100: R3 and R4.
6. Add the controlled redistribution policies on R2 and R3.
7. Verify each protocol separately, then test end-to-end reachability.
8. Capture protocol packets and add your own screenshots to the evidence folder.

## Device and protocol roles

- **R1:** OSPF Area Border Router (ABR), Area 0 ↔ Area 10.
- **R5:** OSPF internal router in Area 10; provides the OSPF-side user LAN.
- **R2:** OSPF/BGP redistribution boundary; AS 65001; iBGP to R3; eBGP to R7.
- **R3:** EIGRP/BGP redistribution boundary; AS 65001; iBGP to R2; eBGP to R8.
- **R4:** EIGRP AS 100 branch router; provides the EIGRP-side user LAN.
- **R7:** External BGP router in AS 65010; advertises `203.0.113.0/24`.
- **R8:** External BGP router in AS 65020; advertises `198.51.100.0/24`.

## Scope boundary

This project is about **protocol operation, route exchange and controlled redistribution**. It deliberately does not add backup links, floating static routes, ECMP design or failover testing. Those will be a separate scenario so that the current lab remains understandable and easier to troubleshoot.

## Safety before configuration

- Do not paste the configuration files blindly. The R1/R4/R5 physical interface assignments are a proposed design and have not been confirmed from their device outputs.
- The existing R2/R3/R7/R8 BGP segment should be preserved. Add the redistribution sections to the existing configuration; do not remove working neighbor statements.
- IOS/IOL syntax can vary slightly by image. If a command is rejected, record the exact error and image version before trying an alternative.
- Save a copy of each router's configuration before changes: `show running-config` and, if supported, `copy running-config startup-config` after a verified stage.

## Main success criteria

The lab is complete when:

- R1–R2 and R1–R5 form the intended OSPF adjacencies, with R1 acting as an ABR between Areas 0 and 10.
- R3–R4 form the EIGRP AS 100 adjacency.
- R2–R3 iBGP, R2–R7 eBGP and R3–R8 eBGP remain established.
- R2 learns the OSPF LAN through OSPF and advertises it into BGP; R3 learns the EIGRP LAN through EIGRP and advertises it into BGP.
- The opposite IGP domains learn eligible remote prefixes through the controlled redistribution policies.
- The test matrix passes and the key protocol packets can be identified in Wireshark.

See each numbered folder for the complete walkthrough.
