# Verification Plan

Run the checks in order. A protocol should be verified locally before testing end-to-end traffic.

## 1. Layer 1/2 and interface addressing

On each router:

```cisco
show ip interface brief
show interfaces description
show ip route connected
```

Expected: all used routed interfaces are `up/up`, with the planned addresses. Resolve interface or link issues before diagnosing routing.

## 2. OSPF verification

On R1, R2 and R5:

```cisco
show ip ospf neighbor
show ip ospf interface brief
show ip ospf database
show ip route ospf
show ip protocols
```

Expected observations:

- R1 forms an OSPF adjacency with R2 in Area 0 and with R5 in Area 10.
- R1 is the ABR because it has interfaces in Area 0 and Area 10.
- R2 should learn the OSPF campus prefix `192.168.10.0/24` as an inter-area route (`O IA`) through R1.
- R5 should learn the Area 0 side through the ABR; routes redistributed from BGP may appear as OSPF external routes (`O E2`) by default.

Useful detail commands:

```cisco
show ip ospf interface Ethernet0/0
show ip ospf database router
show ip ospf database summary
show ip ospf database external
```

## 3. EIGRP verification

On R3 and R4:

```cisco
show ip eigrp neighbors
show ip eigrp topology
show ip protocols
show ip route eigrp
```

Expected observations:

- R3 and R4 form an EIGRP AS 100 neighbor relationship over `10.0.34.0/30`.
- R3 learns `192.168.40.0/24` from R4 as an EIGRP internal route (`D`).
- R4 should learn selected remote prefixes injected from BGP as EIGRP external routes (`D EX`).

## 4. BGP verification

On R2, R3, R7 and R8:

```cisco
show ip bgp summary
show ip bgp
show ip route bgp
show ip bgp neighbors
```

On R2 and R3, the BGP sessions should remain:

- R2–R3: iBGP, AS 65001 to AS 65001.
- R2–R7: eBGP, AS 65001 to AS 65010.
- R3–R8: eBGP, AS 65001 to AS 65020.

Useful prefix checks:

```cisco
show ip bgp 203.0.113.0
show ip bgp 198.51.100.0
show ip bgp 192.168.10.0
show ip bgp 192.168.40.0
```

Expected: `203.0.113.0/24` originates at R7 and `198.51.100.0/24` originates at R8. The campus and branch LANs should be visible in BGP after their respective redistribution boundaries are configured.

## 5. Redistribution-policy verification

On R2:

```cisco
show route-map
show ip prefix-list
show ip route 192.168.10.0
show ip bgp 192.168.10.0
```

On R3:

```cisco
show route-map
show ip prefix-list
show ip route 192.168.40.0
show ip bgp 192.168.40.0
```

Check that the local IGP prefix is learned from the local IGP and is not installed back into that IGP as a competing redistributed copy. Verify that routes imported from BGP into an IGP carry tag 65001 where the platform displays the tag.

## 6. Suggested ping matrix

First verify each host can ping its local gateway.

| Source | Destination | What it proves |
|---|---|---|
| VPC-OSPF `192.168.10.10` | `192.168.10.1` | Local OSPF LAN gateway |
| VPC-EIGRP `192.168.40.10` | `192.168.40.1` | Local EIGRP LAN gateway |
| VPC-OSPF | VPC-EIGRP | OSPF → R2/BGP → R3/EIGRP route exchange and return path |
| VPC-EIGRP | VPC-OSPF | EIGRP → R3/BGP → R2/OSPF route exchange and return path |
| VPC-OSPF | `203.0.113.1` | Campus to AS 65010 loopback |
| VPC-OSPF | `198.51.100.1` | Campus to AS 65020 loopback |
| VPC-EIGRP | `203.0.113.1` | Branch to AS 65010 loopback |
| VPC-EIGRP | `198.51.100.1` | Branch to AS 65020 loopback |

After a successful ping, run `trace`/`traceroute` where supported and record the hop sequence. A VPC traceroute may show different details from a router traceroute because of source addressing and platform behavior.

## 7. Completion checklist

- [ ] OSPF Area 0 and Area 10 adjacencies are established.
- [ ] R1 is confirmed as the OSPF ABR.
- [ ] R2 learns `192.168.10.0/24` through OSPF.
- [ ] EIGRP AS 100 adjacency is established between R3 and R4.
- [ ] R3 learns `192.168.40.0/24` through EIGRP.
- [ ] All three BGP sessions remain established.
- [ ] R2 learns the EIGRP LAN through BGP.
- [ ] R3 learns the OSPF LAN through BGP.
- [ ] External prefixes `203.0.113.0/24` and `198.51.100.0/24` propagate across the BGP core.
- [ ] Redistribution route-maps and tags are present and checked.
- [ ] The bidirectional LAN ping tests succeed.
- [ ] Wireshark captures are saved with brief annotations.
