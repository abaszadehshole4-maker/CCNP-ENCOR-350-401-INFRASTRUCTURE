# Observed result — R1 IP routing table

**Source:** R1 output shared by the lab author in the conversation on 2 December 2026.  
**Command context:** The output is an IP routing table excerpt (`show ip route`), not the BGP table.

Relevant lines supplied:

```text
B     198.51.100.0/24 [20/0] via 10.0.13.2, 00:22:14
B     203.0.113.0/24 [20/0] via 10.0.13.2, 00:22:14
```

## What this proves

- R1 has installed both listed prefixes as BGP routes.
- For both installed routes, the selected next hop is `10.0.13.2`, which is R3 / ISP1 in this topology.
- BGP has supplied a route to the IP routing table for each prefix.

## What this does not prove

- It does not show whether R1 has alternative paths through R4 (`10.0.14.2`) or R2 (`2.2.2.2`) in its BGP table.
- It does not prove that all three R1 BGP neighbors are Established.
- It does not show why R3 beat R4 in the BGP tie-break process.

## Evidence still required

Please capture these two commands on R1:

```cisco
show ip bgp summary
show ip bgp 203.0.113.0
```

The first proves neighbor status. The second shows candidate BGP paths and the path marked best (`*>`). Until those outputs are collected, the baseline should be described as **partially verified**, not fully verified.
