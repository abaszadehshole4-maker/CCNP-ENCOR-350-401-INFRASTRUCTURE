# 05 — Verification and troubleshooting

## Baseline verification checklist

Run on R1:

```cisco
show ip interface brief
show ip bgp summary
show ip bgp 203.0.113.0
show ip route 203.0.113.0
show ip bgp 198.51.100.0
```

Run on R2:

```cisco
show ip interface brief
show ip bgp summary
show ip bgp 203.0.113.0
```

Run on R6:

```cisco
show ip route 203.0.113.0
show ip route 198.51.100.0
show ip bgp
show ip bgp neighbors
```

## How to read `show ip bgp`

A common BGP path line contains:

- Network prefix.
- Next hop.
- MED (shown as `Metric`).
- Local Preference (`LocPrf`).
- Weight.
- AS_PATH and ORIGIN code.

Markers:

- `*` — path is valid.
- `>` — path is the selected best path.
- `*>` — valid and best path.

Example (illustrative only):

```text
*> 203.0.113.0/24  10.0.13.2  0  100  0  65010 65100 i
*  203.0.113.0/24  10.0.14.2  0  100  0  65020 65100 i
*  203.0.113.0/24  10.0.12.2  0  100  0  65030 65100 i
```

Do not treat this example as the actual result from the user's routers; collect and save the real console output.

## Troubleshooting decision guide

### Neighbor is Idle, Active, or Connect

```cisco
show ip interface brief
show ip route <neighbor-ip>
ping <neighbor-ip>
show ip bgp summary
show ip bgp neighbors <neighbor-ip>
```

Check interface state, addressing, remote AS, TCP reachability, update-source, static/IGP routes to loopbacks, and ACLs. For loopback-to-loopback eBGP peers, TTL/multihop may also matter; this topology uses direct eBGP peers and loopback-based iBGP between R1 and R2.

### Neighbor is Established but no prefix is received

```cisco
show ip bgp neighbors <neighbor-ip> advertised-routes
show ip bgp neighbors <neighbor-ip> routes
show ip prefix-list
show route-map
show running-config | section router bgp
```

Check that the originating route exists in the source router's routing table, that its BGP `network` statement matches exactly, and that inbound/outbound filters are not blocking it.

### Route is in BGP table but not in IP routing table

```cisco
show ip bgp <prefix>
show ip route <prefix>
```

Check whether the path is marked best (`>`), whether its next hop is reachable, and whether another routing source with a lower administrative distance installed a different route.

### Only one next hop appears in `show ip route`

This is normally expected. Use `show ip bgp <prefix>` to see the BGP candidate paths. The base configuration does not enable BGP multipath, so the routing table normally installs one selected path.

### Policy changes but route selection does not change

Check that the policy is attached to the correct neighbor and correct direction. Then apply the soft refresh on the correct router and direction. Finally inspect the affected attribute in `show ip bgp <prefix>`.

### `received-routes` is unavailable

The command generally requires inbound soft reconfiguration to be enabled for that neighbor on IOS versions that implement it this way. The base configuration enables it for R1's R3/R4 sessions and R2's R5 session. Route Refresh support may provide an alternative for policy reprocessing, but it does not necessarily create the pre-policy received-routes display.

## Evidence to save for each experiment

Capture screenshots or text output for:

1. `show ip bgp summary` (baseline neighbor status).
2. `show ip bgp 203.0.113.0` (before and after each path-selection experiment).
3. `show ip route 203.0.113.0` (show installed best route).
4. `show ip bgp neighbors <peer> routes` or `advertised-routes` for route-filter exercises.
5. `show ip bgp summary` after soft reset to show the neighbor remains Established.

Save the images in `evidence/screenshots/` with descriptive names, for example:

```text
01-baseline-bgp-summary.png
02-baseline-three-paths.png
03-weight-isp1-wins.png
04-local-pref-isp2-wins.png
05-as-path-prepend.png
06-origin-comparison.png
07-med-comparison.png
08-inbound-filter.png
09-outbound-filter.png
10-route-map-prefix-list.png
```
