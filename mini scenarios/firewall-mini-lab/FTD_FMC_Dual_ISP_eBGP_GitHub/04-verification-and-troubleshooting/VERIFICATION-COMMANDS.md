# BGP Verification Commands

## 1. FTD Diagnostic CLI

```text
show bgp summary
show bgp
show bgp 198.51.100.1
show route 198.51.100.1
show route bgp
show ospf neighbor
show ospf interface
```

What to look for:

- Two BGP neighbors: `192.168.1.1` and `192.168.2.1`.
- Neighbor state: Established.
- Prefix received: `198.51.100.1/32`.
- Two candidate paths may appear in `show bgp 198.51.100.1`.
- One path is marked best. With Number of Paths 1, only the best BGP path normally appears as the selected BGP route in the main routing table.
- `show route 198.51.100.1` may show `B` (BGP) if the BGP route is preferred over OSPF.

## 2. R6, R9 and R10 IOS CLI

```cisco
show ip bgp summary
show ip bgp
show ip bgp 198.51.100.1
show ip route 198.51.100.1
show ip route bgp
show ip protocols
show ip interface brief
```

## 3. Expected AS_PATHs

| FTD receives via | Expected AS_PATH |
|---|---|
| R6 | `65010 65030` |
| R10 | `65020 65030` |

R9 originates the route in AS 65030. R6 or R10 prepends its own AS when advertising the learned prefix to FTD.

## 4. BGP and OSPF coexistence

- OSPF adjacency state is `FULL`.
- BGP neighbor state is `Established`.
- They can both remain active over the same routed interface.
- A BGP route to a prefix normally wins over the same OSPF route on the main RIB because eBGP's default AD is 20 and OSPF's is 110.
- BGP's best-path decision between the R6 and R10 alternatives is made by BGP attributes, not by comparing the BGP path to the OSPF metric.
