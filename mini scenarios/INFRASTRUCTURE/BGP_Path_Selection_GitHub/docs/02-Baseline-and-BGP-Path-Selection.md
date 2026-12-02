# 02 — Baseline and understanding BGP path selection

## Step 1 — Load the baseline configurations

Use the text files in `configs/` as the **base configuration** for each router. Start all routers and confirm that the interface names in the files match the imported IOSv nodes.

## Step 2 — Verify interfaces and IP reachability

On each router:

```cisco
show ip interface brief
```

On R1, check reachability to its directly connected peers and R2's loopback:

```cisco
ping 10.0.13.2
ping 10.0.14.2
ping 10.0.12.2
ping 2.2.2.2
```

A failed ping to a loopback should prompt a check of the static host route and the return route. Do not troubleshoot BGP attributes until basic reachability is working.

## Step 3 — Verify the BGP sessions

On R1:

```cisco
show ip bgp summary
```

The neighbors should be:

| Neighbor | Remote AS | Relationship |
|---|---:|---|
| `2.2.2.2` | 65001 | iBGP with R2 |
| `10.0.13.2` | 65010 | eBGP with R3 / ISP1 |
| `10.0.14.2` | 65020 | eBGP with R4 / ISP2 |

A neighbor is Established when the State/PfxRcd column shows a received-prefix count rather than states such as `Idle`, `Active`, or `Connect`. A count of `0` can still mean the session is Established but no prefixes are being received.

On R2, verify the R1 and R5 neighbors:

```cisco
show ip bgp summary
```

## Step 4 — Verify the BGP paths

On R1:

```cisco
show ip bgp 203.0.113.0
show ip bgp 198.51.100.0
```

For the main prefix, the intended design provides three candidate paths:

- through R3 / AS 65010;
- through R4 / AS 65020;
- through R2 / R5 / AS 65030.

Illustrative path information (not captured output):

| Candidate | Expected next hop at R1 | Expected AS_PATH |
|---|---|---|
| ISP1 | `10.0.13.2` | `65010 65100` |
| ISP2 | `10.0.14.2` | `65020 65100` |
| ISP3 via R2 | `10.0.12.2` | `65030 65100` |

The asterisk `*` marks a valid path. The greater-than sign `>` marks the selected best path. In a baseline with no policy experiments applied, one candidate should have `*>` and the other valid alternatives should normally have `*`.

If fewer than three paths appear, troubleshoot in this order:

1. Check all three R1 neighbors in `show ip bgp summary`.
2. Check that R6 originates the prefix (`show ip bgp` on R6).
3. Check that R3, R4, and R5 receive and advertise it.
4. Check R2's BGP table and confirm it advertises the ISP3 path to R1.
5. Inspect inbound prefix-lists or route-maps that could reject the route.
6. Check next-hop reachability.

## Step 5 — Understand the routing table result

Run on R1:

```cisco
show ip route 203.0.113.0
show ip route 198.51.100.0
```

The routing table normally installs only the selected best BGP path for each prefix. Therefore it is normal for the routing table to show only one next hop even when the BGP table contains several valid paths.

Example from the user's lab output:

```text
B 203.0.113.0/24 [20/0] via 10.0.13.2
```

Interpretation:

- `B` — the route was learned through BGP.
- `20` — BGP external administrative distance on Cisco IOS.
- `0` — the BGP metric shown in this route-table entry.
- `via 10.0.13.2` — R3 is the next hop installed in R1's IP routing table.

This output confirms the currently installed path through ISP1. It does **not** reveal all alternative paths. Use `show ip bgp 203.0.113.0` to inspect those.

## Why might R3 be the baseline winner?

The base configurations do not set Weight, Local Preference, AS_PATH prepending, ORIGIN changes, or MED. The two direct provider paths (R3 and R4) are both eBGP paths and have the same expected AS_PATH length and origin. BGP must continue through its tie-break process to choose between them. The third path via R2 is learned by R1 through iBGP, so, when the earlier attributes tie, eBGP paths are normally preferred over an iBGP path.

The R1 `show ip route` output alone does not prove the exact tie-break that caused R3 to win over R4. To establish that, inspect the full output of `show ip bgp 203.0.113.0`, including all attributes and any path-selection details shown by your IOS version.

## BGP best-path order used by this lab

A simplified Cisco IOS order for the attributes being studied is:

1. Highest Weight.
2. Highest Local Preference.
3. Prefer a locally originated path.
4. Shortest AS_PATH.
5. Lowest ORIGIN code: IGP (`i`), then EGP (`e`), then Incomplete (`?`).
6. Lowest MED, subject to the MED comparison rules. The lab explicitly enables `bgp always-compare-med` for the cross-provider MED exercise.
7. Prefer eBGP over iBGP.
8. Lowest IGP metric to the BGP next hop, followed by later tie-break criteria.

This is a learning summary, not the complete decision process for every IOS release and every optional BGP feature. The experiments isolate one attribute at a time so that the result is easier to interpret.

## Commands to keep at hand

```cisco
show ip bgp summary
show ip bgp 203.0.113.0
show ip route 203.0.113.0
show ip bgp neighbors 10.0.13.2 routes
show ip bgp neighbors 10.0.14.2 routes
```
