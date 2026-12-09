# Troubleshooting Guide

## 1. OSPF neighbor does not reach FULL

Check:

```cisco
show ip interface brief
show ip ospf neighbor
show ip ospf interface
show ip protocols
```

Common causes:

- The two ends are not in the same subnet.
- The OSPF area number differs across the link.
- Interface is shutdown or the EVE link is disconnected.
- Hello/dead timers or authentication settings do not match.
- The interface was made passive on the side where a neighbor is expected.

For this design, R1–R2 must be Area 0 and R1–R5 must be Area 10.

## 2. EIGRP neighbor is missing

Check:

```cisco
show ip interface brief
show ip eigrp neighbors
show ip protocols
show ip eigrp interfaces detail
```

Common causes:

- EIGRP AS numbers differ (both sides must use AS 100).
- The `network` statement does not select the link interface.
- One side is passive on the neighbor-facing interface.
- IP addressing or link state is incorrect.
- An authentication or K-value mismatch exists.

## 3. BGP session is established but prefix count is zero

A successful TCP/BGP session does not mean a prefix is being advertised. Check:

```cisco
show ip bgp summary
show ip bgp
show running-config | section router bgp
show ip route <prefix>
```

For a BGP `network` statement, the exact prefix and mask must already exist in the local routing table. Also check outbound filters and whether the neighboring AS has an eligible route.

## 4. A route is in the BGP table but not the IP routing table

Check:

```cisco
show ip bgp <prefix>
show ip route <prefix>
show ip bgp rib-failure
```

A BGP path can be valid in the BGP table but not selected for the main routing table because another route source has a better administrative distance, or because the next hop is not resolvable. Compare the next hop and the route source.

## 5. Redistribution is not working

Check:

```cisco
show route-map
show ip prefix-list
show ip protocols
show ip route <prefix>
show ip bgp <prefix>
```

Common causes:

- The source IGP does not actually know the route.
- The route-map denies the prefix or the sequence ordering is wrong.
- A prefix-list does not match the exact prefix/mask.
- EIGRP redistribution is missing its seed metric.
- The route tag is being matched by a deny sequence.
- The destination protocol has a competing route or cannot resolve the next hop.

## 6. Ping fails even though a route exists

Check both directions. A successful forward route is not sufficient; the destination needs a return route to the source network. Also verify the source address used by the ping, the host default gateway, and any ACL/firewall policy.

Useful commands:

```cisco
show ip route <destination>
show ip cef <destination>
ping <destination>
ping <destination> source <interface-or-address>
traceroute <destination>
```

## 7. Safe troubleshooting rule

Change one thing at a time. Capture the current output, make one correction, and repeat the same verification command. Do not remove route-maps, tags or filters simply to make a prefix appear; first determine why the policy rejected it.
