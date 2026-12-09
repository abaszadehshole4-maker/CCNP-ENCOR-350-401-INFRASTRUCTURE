# Scenario and Learning Objectives

## 1. The business situation

Imagine a company that has grown through several departments and a remote branch. The main campus uses OSPF because the network is large enough to benefit from a hierarchical design. A smaller branch uses EIGRP. The company also connects to two external autonomous systems, each representing a separate partner, service provider or test network.

The company does **not** want OSPF and EIGRP running across every router. Each routing protocol should stay within the domain where it belongs. BGP provides the inter-domain exchange layer, while two edge routers translate selected routes between BGP and the local IGP.

This gives us three routing systems with clearly defined responsibilities:

- OSPF describes reachability inside the campus routing domain.
- EIGRP describes reachability inside the branch routing domain.
- BGP carries approved routes between the autonomous systems and across the enterprise core.

## 2. Why this scenario matters

Knowing how to configure each routing protocol separately is only the first step. In a real network, routers often run more than one routing process and must exchange routes between them. The difficult part is not just making a command succeed. The difficult part is controlling **which routes enter which protocol**, checking the next hop, preventing feedback, and proving that the final forwarding path is correct.

This lab therefore focuses on the boundary routers:

- **R2** is an OSPF/BGP boundary. It learns the OSPF campus prefix and injects it into BGP. It also injects eligible BGP prefixes into OSPF.
- **R3** is an EIGRP/BGP boundary. It learns the EIGRP branch prefix and injects it into BGP. It also injects eligible BGP prefixes into EIGRP.

R2 and R3 are in the same BGP autonomous system (AS 65001), so they use iBGP to exchange BGP information. R7 and R8 belong to separate external autonomous systems and use eBGP with the edge routers.

## 3. The five consolidated objectives

### Objective 1 — Understand OSPF hierarchy

Build Area 0 and Area 10. R1 connects the non-backbone area to the backbone and therefore acts as an ABR. R5 is an Area 10 router. R2 joins Area 0 on the BGP side. Learn to verify:

- OSPF neighbor state (normally `FULL` for these point-to-point Ethernet lab links).
- Area membership and interface network type.
- Link-State Database (LSDB) contents.
- `O`, `O IA` and `O E2` route codes.

**What success means:** the OSPF LAN behind R5 is reachable from R2, and OSPF-learned routes appear as expected in the OSPF routing table.

### Objective 2 — Understand EIGRP operation

Build EIGRP AS 100 between R3 and R4. R4 advertises the branch LAN, and R3 becomes the EIGRP/BGP boundary. Learn to verify:

- EIGRP neighbor adjacency.
- Topology-table entries and feasible successor information where applicable.
- Internal (`D`) versus external (`D EX`) routes.
- The metric required when redistributing BGP into classic EIGRP.

**What success means:** R3 learns the EIGRP branch LAN, and R4 learns selected remote routes through EIGRP external route injection.

### Objective 3 — Operate the BGP core

Keep R2 and R3 in AS 65001, with R7 in AS 65010 and R8 in AS 65020. Learn to interpret:

- `Established` neighbor state and `State/PfxRcd`.
- `*` (valid), `>` (best) and `i` (iBGP path indicator in the BGP table).
- AS_PATH, NEXT_HOP, LOCAL_PREF, WEIGHT and ORIGIN.
- Why a BGP session can be established while the prefix count is zero.

**What success means:** the BGP sessions remain established and the two external test prefixes are visible at the expected routers.

### Objective 4 — Control redistribution and prevent route feedback

Redistribution is a boundary operation, not a command to place everywhere. The lab uses route-maps and tags to mark routes injected from BGP into an IGP and then deny those tagged routes if they are offered back to BGP. Prefix-list exclusions prevent a domain's own LAN prefix from being sent back into its source IGP through BGP.

**What success means:** the intended prefixes cross the boundary, while routes that would loop back into their originating IGP are filtered.

### Objective 5 — Validate the forwarding plane and capture evidence

A route in a control-plane table is not the same as a successful end-to-end test. Validate routes, next hops, source addresses, ping and traceroute. Capture the routing protocols on their corresponding links and annotate the screenshots.

**What success means:** a test host in the OSPF LAN can reach the EIGRP LAN and the external loopbacks, and vice versa, with the expected route entries visible along the path.

## 4. Protocol responsibilities at a glance

| Protocol | Where it runs | Main job in this lab | Key verification |
|---|---|---|---|
| OSPF process 10 | R1, R5, R2 | Campus routing; Area 0 and Area 10 | `show ip ospf neighbor`, `show ip route ospf` |
| EIGRP AS 100 | R3, R4 | Branch routing | `show ip eigrp neighbors`, `show ip route eigrp` |
| BGP AS 65001 | R2, R3 | Enterprise BGP core and iBGP exchange | `show ip bgp summary`, `show ip bgp` |
| BGP AS 65010 | R7 | First external AS | `show ip bgp` |
| BGP AS 65020 | R8 | Second external AS | `show ip bgp` |

## 5. Concepts to remember

### IGP `network` versus BGP `network`

The `network` command has different jobs depending on the routing protocol:

- In OSPF and classic EIGRP, a `network` statement selects local interfaces whose addresses match the statement. Those interfaces participate in the IGP (subject to passive-interface settings).
- In BGP, a `network PREFIX mask MASK` statement originates that exact prefix only when a matching route exists in the local routing table. It does not mean “advertise every connected interface.”

### Redistribution

Redistribution imports routes from one routing source into another. A route-map can permit, deny, set metrics, set tags or match prefixes. Redistribution should be deliberate; broad redistribution can create suboptimal paths or routing loops.

### iBGP split-horizon rule

A BGP route learned from one iBGP neighbor is not normally advertised to another iBGP neighbor. This lab has only R2 and R3 as iBGP peers, so no route reflector is needed. eBGP-learned routes can be advertised to an iBGP peer, and an iBGP-learned route can be advertised to an eBGP peer, subject to normal BGP rules.

### Administrative distance reminder (Cisco defaults)

| Route source | Default administrative distance |
|---|---:|
| eBGP | 20 |
| EIGRP internal | 90 |
| OSPF | 110 |
| EIGRP external | 170 |
| iBGP | 200 |

Administrative distance is local to the router and chooses between route sources for the same prefix. It is not the same as BGP path selection.

## 6. What is intentionally not included

No backup-path design, primary-link shutdown test, floating static route, HSRP/GLBP or automatic failover is included here. Those topics belong in a separate dedicated lab so the protocol-integration scenario remains focused.
