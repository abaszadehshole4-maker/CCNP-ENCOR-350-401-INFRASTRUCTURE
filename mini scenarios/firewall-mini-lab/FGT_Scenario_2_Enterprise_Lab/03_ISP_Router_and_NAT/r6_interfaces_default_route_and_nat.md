# 6. R6 ISP router, default route, and second NAT stage

## Confirmed upstream interface and default route

The user reported the following from R6:

- `Ethernet0/0` status: `up/up`
- Address assignment: DHCP
- Current DHCP address: `192.168.110.142/24`
- Routing table contains: `S* 0.0.0.0/0 via 192.168.110.2`

This means R6 already has a default route through the VMware VMnet8 NAT gateway. Do not add a duplicate static default route unless the DHCP-learned route disappears and the gateway has been rechecked.

Verify current status because DHCP leases can change:

```cisco
show ip interface brief
show ip route
show running-config interface Ethernet0/0
```

## FGT-facing interface

The intended R6 interface facing FGT is `Ethernet0/1` with `192.168.1.1/24`. The FGT WAN address is `192.168.1.2/24`.

```cisco
configure terminal
interface Ethernet0/1
 ip address 192.168.1.1 255.255.255.0
 no shutdown
exit
end
```

If it is already configured and FGT can ping `192.168.1.1`, do not reconfigure it.

## Why a second NAT is used

1. A VPC starts with a private address, for example `10.10.10.10`.
2. FGT policy 100 performs source NAT to the outgoing FGT WAN interface address `192.168.1.2`.
3. R6 receives a packet sourced from `192.168.1.2` on its inside interface E0/1.
4. R6 performs a second source translation to its E0/0 DHCP address, currently `192.168.110.142`.
5. VMware NAT then handles traffic beyond the VMnet8 gateway `192.168.110.2`.

This is a nested/double-NAT lab path. The source address changes at each NAT boundary. Reply traffic is translated back by the stateful NAT mappings.

## Check existing NAT before adding rules

```cisco
show running-config | include ip nat
show access-lists
show ip nat statistics
show ip nat translations
```

Do not create a duplicate ACL or NAT rule if one already exists. The following is the intended simple lab configuration if no conflicting NAT rules exist and the interface roles match the topology:

```cisco
configure terminal
ip access-list standard FGT_NAT
 permit host 192.168.1.2
exit
interface Ethernet0/1
 ip nat inside
exit
interface Ethernet0/0
 ip nat outside
exit
ip nat inside source list FGT_NAT interface Ethernet0/0 overload
end
```

Explanation:

- `FGT_NAT` matches the source address that arrives from FGT after the first NAT.
- E0/1 is the inside NAT interface because it faces FGT.
- E0/0 is the outside NAT interface because it faces Cloud0/VMnet8.
- `overload` lets multiple sessions share the one E0/0 address using port translation.

## Verify R6 NAT

Generate a new traffic flow from VPC1, then run:

```cisco
show ip nat translations
show ip nat statistics
show access-lists FGT_NAT
```

The NAT table may be empty when no matching traffic is active. Create a fresh ping or other allowed test, then check again. A translation entry should show the inside-local/inside-global/outside tuple, but exact rows vary with the destination and protocol.
