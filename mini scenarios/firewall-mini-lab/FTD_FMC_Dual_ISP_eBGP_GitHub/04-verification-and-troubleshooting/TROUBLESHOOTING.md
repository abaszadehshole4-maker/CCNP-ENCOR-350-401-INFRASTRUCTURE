# BGP Troubleshooting

## 1. Neighbor is Idle or Active

Check both sides of the peer:

- Correct peer IP address.
- Correct remote AS number.
- Local interface is up/up.
- The peer IP is directly connected and reachable.
- No ACL or control-plane policy is blocking TCP/179.
- Both sides have activated the IPv4 address family.
- If a password is configured, it must match on both peers. This base lab leaves authentication disabled.

Useful commands:

```cisco
show ip interface brief
show ip route <peer-ip>
ping <peer-ip>
show ip bgp summary
```

On FTD:

```text
show interface ip brief
show route <peer-ip>
show bgp summary
```

## 2. Neighbor is Established but prefix count is zero

A BGP session can establish even if no prefixes are exchanged. Check:

- R9 Loopback0 is up/up.
- R9's routing table contains exactly `198.51.100.1/32`.
- The `network 198.51.100.1 mask 255.255.255.255` statement is under IPv4 address-family.
- Neighbor address-family activation is present on both sides.
- No inbound/outbound prefix-list, route-map or access-list is filtering the prefix.

On R9:

```cisco
show ip route 198.51.100.1
show ip bgp 198.51.100.1
show ip bgp summary
```

## 3. FTD receives the route from only one upstream

Check the BGP table and neighbor prefix counts separately:

```text
show bgp summary
show bgp 198.51.100.1
```

Then check R6 and R10:

```cisco
show ip bgp 198.51.100.1
show ip bgp summary
```

Do not infer route exchange merely from OSPF adjacency. OSPF FULL and BGP Established are separate protocol states.

## 4. BGP route appears in BGP table but not the main RIB

Possible explanations:

- Another protocol has a better administrative distance (for example a static route).
- The BGP next hop is inaccessible.
- The path is not the selected best path.
- The route is not eligible for installation.

Inspect:

```text
show bgp 198.51.100.1
show route 198.51.100.1
```

## 5. BGP path selection is not OSPF ECMP

The paths received by FTD are expected to have these AS_PATHs:

- `65010 65030`
- `65020 65030`

They have equal AS_PATH length (two ASNs) but different AS_PATH sequences. Do not assume they qualify for BGP multipath. Inspect Local Preference, Weight, AS_PATH, Origin, MED and IGP metric to the next hop. The default BGP Number of Paths is 1.

## 6. Do not fix by changing multiple things at once

Change one item, deploy if FMC-managed, and re-check. Keep the working OSPF adjacencies and the previous NAT policy intact while troubleshooting the BGP control plane.
