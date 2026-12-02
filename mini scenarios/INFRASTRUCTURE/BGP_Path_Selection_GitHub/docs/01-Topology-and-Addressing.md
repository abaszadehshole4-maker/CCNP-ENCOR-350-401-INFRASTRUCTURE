# 01 — Topology and addressing

## Router roles

| Router | AS | Function | Key peers |
|---|---:|---|---|
| R1 | 65001 | Customer edge 1 | R2, R3, R4 |
| R2 | 65001 | Customer edge 2 | R1, R5 |
| R3 | 65010 | ISP1 | R1, R6 |
| R4 | 65020 | ISP2 | R1, R6 |
| R5 | 65030 | ISP3 | R2, R6 |
| R6 | 65100 | Destination/origin AS | R3, R4, R5 |

## Link addressing

| Link | Subnet | First endpoint | Second endpoint | BGP type |
|---|---|---|---|---|
| R1–R2 | `10.0.12.0/30` | R1 `10.0.12.1` | R2 `10.0.12.2` | iBGP between loopbacks |
| R1–R3 | `10.0.13.0/30` | R1 `10.0.13.1` | R3 `10.0.13.2` | eBGP |
| R1–R4 | `10.0.14.0/30` | R1 `10.0.14.1` | R4 `10.0.14.2` | eBGP |
| R2–R5 | `10.0.25.0/30` | R2 `10.0.25.1` | R5 `10.0.25.2` | eBGP |
| R3–R6 | `10.0.36.0/30` | R3 `10.0.36.1` | R6 `10.0.36.2` | eBGP |
| R4–R6 | `10.0.46.0/30` | R4 `10.0.46.1` | R6 `10.0.46.2` | eBGP |
| R5–R6 | `10.0.56.0/30` | R5 `10.0.56.1` | R6 `10.0.56.2` | eBGP |

## Loopbacks and advertised networks

| Router | Loopback / prefix | Use |
|---|---|---|
| R1 | `1.1.1.1/32` | iBGP router ID and update source |
| R2 | `2.2.2.2/32` | iBGP router ID and update source |
| R3 | `3.3.3.3/32` | BGP router ID |
| R4 | `4.4.4.4/32` | BGP router ID |
| R5 | `5.5.5.5/32` | BGP router ID |
| R6 | `6.6.6.6/32` | BGP router ID |
| R6 | `203.0.113.0/24` | Main destination prefix |
| R6 | `198.51.100.0/24` | Secondary filtering prefix |

## How the three paths reach R1

1. **ISP1 path:** R6 advertises the main prefix to R3 (AS 65010). R3 advertises it to R1 over eBGP. R1's next hop for this path is `10.0.13.2`.
2. **ISP2 path:** R6 advertises the main prefix to R4 (AS 65020). R4 advertises it to R1 over eBGP. R1's next hop for this path is `10.0.14.2`.
3. **ISP3 path:** R6 advertises the main prefix to R5 (AS 65030). R5 advertises it to R2 over eBGP. R2 advertises its learned route to R1 over iBGP. Because R2 has `neighbor 1.1.1.1 next-hop-self`, R1 should see R2 (`10.0.12.2`) as the next hop for this path.

The expected AS_PATH values before any experiment are:

| Path | Expected AS_PATH at R1 |
|---|---|
| ISP1 via R3 | `65010 65100` |
| ISP2 via R4 | `65020 65100` |
| ISP3 via R2 | `65030 65100` |

The exact display can vary slightly by IOS release and output format. Use the actual BGP table as evidence.

## Why the iBGP session uses loopbacks

R1 and R2 peer using their loopback addresses (`1.1.1.1` and `2.2.2.2`) and `update-source Loopback0`. The base configuration includes static host routes to reach the remote loopback. In a larger routed network, an IGP or another reachability mechanism would normally provide this reachability.

## Topology files

- `topology/bgp-path-selection.unl` — EVE-NG lab file.
- `topology/topology.dot` — editable Graphviz source.
- `topology/topology.png` — supplied topology image.
