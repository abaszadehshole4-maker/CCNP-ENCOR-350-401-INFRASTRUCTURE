# FTD/FMC OSPF Area 0 and Connected Route Redistribution Lab

**Platform:** Cisco Secure Firewall Threat Defense (FTD) 7.3 managed by FMC 7.3  
**Routers:** R6 and R9 (Cisco IOS/IOL/EVE-NG)  
**Lab focus:** OSPF neighbor formation, learning a remote loopback, and advertising FTD-connected Corporate, Guest, and Server VLAN networks into OSPF using a prefix-list-filtered route map.

> This package documents the user's current EVE-NG topology and separates confirmed progress from steps still to complete. Confirm interface states, device names, and the actual running configuration before applying any change.

## Five-folder structure

1. `01-topology-ip-plan` — topology, IP plan, interface and zone roles.
2. `02-router-configurations` — R6 and R9 IOS configuration snippets.
3. `03-fmc-ftd-ospf` — FMC OSPF, prefix list, route map, and connected redistribution.
4. `04-verification-troubleshooting` — verification commands, expected routes, and common failure checks.
5. `05-evidence-rollback` — evidence checklist, safe change order, NAT test notes, and rollback.

## Current lab status (from the user's reported results)

- R6–R9 physical link works and ping succeeds.
- R6–R9 OSPF adjacency reached FULL.
- R9 Loopback0 is `198.51.100.1/32`.
- FTD G0/1 is `192.168.1.2/24`; R6 Ethernet0/0 is planned/reported as `192.168.1.1/24`.
- FTD was configured for OSPF Area 0 through FMC. The user reported that `198.51.100.1` appeared in FTD's routing table. Confirm its route code and next hop with `show route 198.51.100.1` and `show route ospf`.
- Connected redistribution of the three VLAN subnets from FTD is the next major configuration task.
- The user previously reported a static route for Corporate VLAN 10 on R6. Do not remove it until the OSPF external advertisements have been verified.
- NAT rules exist for all three VLANs. Previous output showed Corporate PAT hits and zero Guest/Server hits at that observation time. Do not assume every rule is currently operational.

## Quick start

Read these files in order:

1. `01-topology-ip-plan/topology-and-addressing.md`
2. `02-router-configurations/r6-r9-ospf-configs.txt`
3. `03-fmc-ftd-ospf/fmc-ftd-ospf-and-redistribution.md`
4. `04-verification-troubleshooting/verification-commands.md`
5. `05-evidence-rollback/change-safety-and-nat-test.md`

## Important distinctions

- OSPF process IDs are locally significant. R6/R9 use process 10; FTD uses Process 1 in FMC. They do **not** need to match.
- The FTD–R6 network is `192.168.1.0/24`, not `/30`.
- The R6–R9 transit network is `172.16.12.0/30`.
- FTD G0/0 is the physical parent. It has no IP address and no security zone in this design. The VLAN subinterfaces carry the IP addresses and zones.
- Connected redistribution on FTD makes FTD an OSPF ASBR. The route map limits redistribution to the three VLAN prefixes.
- The R6 static route for Corporate may hide the OSPF external route in R6's routing table because a static route has a lower administrative distance. Check the OSPF external LSDB as well; do not conclude that redistribution failed from the RIB alone.
- Do not disable or delete NAT until the routing-only test is ready and return routes are verified.

## Official references

See `REFERENCES.md` for Cisco 7.3 documentation and the OSPF troubleshooting guide.
