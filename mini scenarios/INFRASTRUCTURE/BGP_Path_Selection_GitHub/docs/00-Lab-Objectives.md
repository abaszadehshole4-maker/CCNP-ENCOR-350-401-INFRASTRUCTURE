# 00 — Lab objectives and learning outcomes

## The network problem being modelled

A customer network (AS 65001) has connections to three providers. All three providers can reach the same remote destination, `203.0.113.0/24`. The customer needs to understand which path BGP selects and how to influence that choice.

This is a **BGP path-selection and routing-policy lab**, not a Policy-Based Routing (PBR) lab. BGP selects a preferred route based on route attributes. PBR is not required for the behaviours demonstrated here.

## Main objective

Learn to inspect multiple BGP candidate paths for one prefix, understand why one path is selected, and deliberately change the selected path by changing one BGP attribute at a time.

## Specific learning outcomes

After completing the lab, you should be able to:

1. Explain the difference between eBGP and iBGP in this topology.
2. Trace the main prefix from R6 (origin AS 65100) to R1 through ISP1, ISP2, and ISP3.
3. Verify BGP neighbor state and distinguish a session problem from a route-policy problem.
4. Interpret the `show ip bgp` output, including next hop, Weight, Local Preference, MED, AS_PATH, ORIGIN, `*`, and `>`.
5. Explain why the BGP table can contain several paths while `show ip route` normally installs only one best path.
6. Change path selection using Weight, Local Preference, AS_PATH prepending, ORIGIN, and MED.
7. Filter routes inbound and outbound using prefix-lists.
8. Use route-maps to match a prefix and change an attribute without accidentally dropping unrelated routes.
9. Refresh BGP policy without a hard reset and verify that the neighbor remains Established.

## The two prefixes

| Prefix | Purpose | Origin |
|---|---|---|
| `203.0.113.0/24` | Main path-selection destination | R6, AS 65100 |
| `198.51.100.0/24` | Secondary prefix for filtering tests | R6, AS 65100 |

The prefixes are reserved for documentation and are used only as lab examples.

## What success looks like

The lab is successful when you can demonstrate all of the following with actual command output:

- R1's three BGP neighbors are Established: R2 (`2.2.2.2`), R3 (`10.0.13.2`), and R4 (`10.0.14.2`).
- R1's BGP table for `203.0.113.0/24` shows the available candidate paths from R3, R4, and R2 (the R2 path represents ISP3 via R5).
- Exactly one path is marked best with `>` in the normal baseline.
- `show ip route 203.0.113.0` installs the selected best path.
- Each experiment changes the expected attribute and, when all higher-priority attributes are equal, changes the `>` marker as described.
- Route filtering changes which prefixes are accepted or advertised to the selected neighbor.
- The neighbor stays Established after a soft policy refresh.

A successful ping alone is not enough to prove BGP path selection. The BGP table and neighbor state are the primary evidence.

## Out of scope

This package does not configure BGP multipath, PBR, route reflectors, MPLS, or production ISP policies. These can be separate future labs.
