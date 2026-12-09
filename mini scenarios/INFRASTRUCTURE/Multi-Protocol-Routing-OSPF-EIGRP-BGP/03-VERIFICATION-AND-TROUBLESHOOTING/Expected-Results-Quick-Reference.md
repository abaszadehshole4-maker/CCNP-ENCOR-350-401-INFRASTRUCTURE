# Expected Results — Quick Reference

| Router | Expected route or state | Expected source / clue |
|---|---|---|
| R1 | OSPF neighbor with R2 and R5 | `FULL`; Area 0 and Area 10 interfaces |
| R2 | `192.168.10.0/24` | OSPF inter-area route (`O IA`) |
| R2 | `192.168.40.0/24` | BGP route learned from R3 (iBGP) |
| R2 | `203.0.113.0/24` | eBGP from R7; AS_PATH includes 65010 |
| R2 | `198.51.100.0/24` | iBGP from R3; AS_PATH includes 65020 |
| R3 | `192.168.40.0/24` | EIGRP internal route (`D`) from R4 and BGP redistribution into AS 65001 |
| R3 | `192.168.10.0/24` | BGP route learned from R2 through iBGP |
| R3 | `203.0.113.0/24` | iBGP from R2; AS_PATH includes 65010 |
| R3 | `198.51.100.0/24` | eBGP from R8; AS_PATH includes 65020 |
| R4 | Remote campus/external prefixes | EIGRP external (`D EX`) where injected from BGP |
| R5 | Remote branch/external prefixes | OSPF external (`O E2`) where injected from BGP |
| R7 | Enterprise LAN prefixes and AS 65020 prefix | BGP routes learned from R2; AS_PATH identifies AS 65001 and, for R8's prefix, AS 65020 |
| R8 | Enterprise LAN prefixes and AS 65010 prefix | BGP routes learned from R3; AS_PATH identifies AS 65001 and, for R7's prefix, AS 65010 |

**Caution:** Exact BGP table formatting, OSPF external metric display, and EIGRP external metric display vary by IOS image. Verify the route source, prefix, next hop and AS_PATH rather than relying on spacing or a single exact line.
