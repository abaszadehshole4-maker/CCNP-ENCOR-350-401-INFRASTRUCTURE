# BGP iBGP + eBGP + Policy-Based Routing Lab

Cisco IOS-style lab | 5 routers | EVE-NG/GNS3

## 1. Objectives
Build enterprise AS 65010 with two edge routers and two ISP ASNs. Establish iBGP inside the enterprise and eBGP to each ISP. Use PBR on the core router to steer selected LAN traffic to a chosen edge.

**Key distinction:** BGP learns routes and selects paths. PBR uses ACLs and route-maps to override normal destination-based forwarding for matching packets. PBR does not change BGP best-path selection.

## 2. Topology

```text
 LAN-A 10.10.10.0/24       LAN-B 10.20.20.0/24
          |                         |
          +---------- R1 CORE ------+
                      /    \
                iBGP /      \ iBGP
                    /        \
                R2 EDGE1    R3 EDGE2
                    |           |
                  eBGP        eBGP
                    |           |
                 R4 ISP1     R5 ISP2
                AS 65001    AS 65002
             203.0.113.0/24 198.18.1.0/24
```

Links:
- R1 G0/2–R2 G0/0: 10.0.12.0/30
- R1 G0/3–R3 G0/0: 10.0.13.0/30
- R2 G0/1–R4 G0/0: 192.0.2.0/30
- R3 G0/1–R5 G0/0: 198.51.100.0/30

## 3. Addressing table

| Router | AS | Interface | Address |
|---|---:|---|---|
| R1 | 65010 | G0/0 LAN-A | 10.10.10.1/24 |
| R1 | 65010 | G0/1 LAN-B | 10.20.20.1/24 |
| R1 | 65010 | G0/2 to R2 | 10.0.12.1/30 |
| R1 | 65010 | G0/3 to R3 | 10.0.13.1/30 |
| R2 | 65010 | G0/0 to R1 | 10.0.12.2/30 |
| R2 | 65010 | G0/1 to R4 | 192.0.2.1/30 |
| R3 | 65010 | G0/0 to R1 | 10.0.13.2/30 |
| R3 | 65010 | G0/1 to R5 | 198.51.100.1/30 |
| R4 | 65001 | G0/0 to R2 | 192.0.2.2/30 |
| R4 | 65001 | Lo0 test prefix | 203.0.113.1/24 |
| R5 | 65002 | G0/0 to R3 | 198.51.100.2/30 |
| R5 | 65002 | Lo0 test prefix | 198.18.1.1/24 |

## 4. PBR traffic plan

| Ingress traffic on R1 | PBR next hop | Expected path |
|---|---|---|
| Source 10.10.10.0/24 to 203.0.113.0/24 | 10.0.12.2 | R1 → R2 → R4 |
| Source 10.20.20.0/24 to 198.18.1.0/24 | 10.0.13.2 | R1 → R3 → R5 |

The test destinations are intentionally different to make each path easy to verify. This base lab is not claiming that the same destination is reachable through both ISPs.

## 5. Stage 0 — Prepare
1. Add five Cisco routers to EVE-NG/GNS3.
2. Connect links according to the topology.
3. Start routers.
4. Check interface names using `show ip interface brief`.
5. Substitute interface names if your image uses Ethernet0/x or another naming convention.

## 6. Stage 1 — Configure R1
Paste `configs/R1-CORE.cfg`.

R1 is the enterprise core in AS 65010. Both BGP neighbors are in the same AS, so the sessions are iBGP. The `network` commands originate LAN prefixes because the exact connected routes exist in R1's routing table.

## 7. Stage 2 — Configure R2
Paste `configs/R2-EDGE1.cfg`.

R2 peers with R1 using iBGP and with R4 using eBGP. `next-hop-self` makes R2 the next hop for ISP-learned routes advertised to R1, so R1 does not need to resolve the ISP-facing next-hop address.

## 8. Stage 3 — Configure R3
Paste `configs/R3-EDGE2.cfg`.

R3 peers with R1 using iBGP and R5 using eBGP. `next-hop-self` serves the same purpose as on R2.

## 9. Stage 4 — Configure R4 (ISP1)
Paste `configs/R4-ISP1.cfg`. R4 originates 203.0.113.0/24 using its connected Loopback0 network.

## 10. Stage 5 — Configure R5 (ISP2)
Paste `configs/R5-ISP2.cfg`. R5 originates 198.18.1.0/24 using its connected Loopback0 network.

## 11. Stage 6 — Verify BGP
Run on all routers:

```cisco
show ip interface brief
show ip bgp summary
show ip bgp
show ip route bgp
show ip protocols
```

Expected sessions:
- R1–R2: iBGP
- R1–R3: iBGP
- R2–R4: eBGP
- R3–R5: eBGP

R1 should learn both external test prefixes. The ISP routers should learn enterprise LAN routes through their respective edge routers.

## 12. Stage 7 — Understand PBR on R1
The R1 configuration contains two extended ACLs, two route-maps and two interface policies.

LAN-A policy:
```cisco
ip access-list extended LAN-A-TO-ISP1
 permit ip 10.10.10.0 0.0.0.255 203.0.113.0 0.0.0.255
route-map PBR-LAN-A permit 10
 match ip address LAN-A-TO-ISP1
 set ip next-hop 10.0.12.2
interface GigabitEthernet0/0
 ip policy route-map PBR-LAN-A
```

LAN-B policy:
```cisco
ip access-list extended LAN-B-TO-ISP2
 permit ip 10.20.20.0 0.0.0.255 198.18.1.0 0.0.0.255
route-map PBR-LAN-B permit 10
 match ip address LAN-B-TO-ISP2
 set ip next-hop 10.0.13.2
interface GigabitEthernet0/1
 ip policy route-map PBR-LAN-B
```

PBR is applied inbound on the LAN-facing interfaces. Nonmatching traffic follows the normal routing table. The configured next hop must be reachable.

## 13. Stage 8 — Verify PBR
On R1:

```cisco
show ip policy
show route-map
show ip access-lists
show running-config | section route-map
show running-config | include ip policy
```

Generate traffic from actual hosts behind R1 and check ACL/route-map counters. Router-originated pings do not enter the LAN interface and therefore do not test this ingress PBR policy.

## 14. Stage 9 — Test
Host-A: 10.10.10.10/24, gateway 10.10.10.1. Ping and traceroute 203.0.113.1. Expected forward path: R1 → R2 → R4.

Host-B: 10.20.20.10/24, gateway 10.20.20.1. Ping and traceroute 198.18.1.1. Expected forward path: R1 → R3 → R5.

Check return routing as well. R4 should learn enterprise LAN prefixes through R2; R5 should learn them through R3. If ping fails, check host gateway, forward route, return route, interface state and host firewall.

## 15. Troubleshooting

| Symptom | Checks |
|---|---|
| BGP session down | Peer IP, remote AS, interface state, IP reachability, TCP/179 |
| R1 missing an ISP prefix | ISP network statement, eBGP, edge BGP table, iBGP, next-hop-self |
| PBR does not match | ACL source/destination, ACL counters, correct ingress interface |
| Next hop unusable | Check reachability to 10.0.12.2 or 10.0.13.2 |
| Ping fails | Return route, host gateway, loopback destination, firewall |
| PBR counter does not increase | Test from a host behind R1, not a router-originated ping |

## 16. Useful commands

```cisco
show ip bgp summary
show ip bgp
show ip route bgp
show ip route 203.0.113.0
show ip route 198.18.1.0
show ip policy
show route-map
show ip access-lists
show ip interface brief
```

## 17. Advanced extension
After the base lab works, advertise the same destination prefix from both ISPs. Compare BGP best-path selection with PBR steering. Plan return routing and failure handling carefully; this is a separate extension.

## 18. Knowledge check
1. Which sessions are iBGP and which are eBGP?
2. Why is next-hop-self used on R2 and R3?
3. Why is PBR applied inbound on R1 LAN interfaces?
4. What do the extended ACLs match?
5. Does PBR change BGP best-path selection?
6. Why must testing be done from hosts behind R1?
7. How do you verify the return path?

## 19. GitHub evidence checklist
- Topology screenshot.
- `show ip bgp summary` from all routers.
- `show ip bgp` and `show ip route bgp` from R1.
- `show ip policy`, `show route-map` and ACL counters from R1.
- Host traceroute evidence for both paths.
- Short explanation of BGP route learning versus PBR packet steering.

## 20. Platform note
This is a classic Cisco IOS-style example. Interface names and feature support vary by EVE-NG image and software release. Verify commands with CLI help if your image differs. The address ranges are for a contained lab.
