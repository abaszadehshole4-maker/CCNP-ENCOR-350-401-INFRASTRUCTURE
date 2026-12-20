# R6 BGP Configuration — AS 65010 (ISP1)

## Objective

R6 peers with FTD on `192.168.1.0/24` and with R9 on `172.16.12.0/30`. It receives R9's Loopback0 route and advertises it to FTD through eBGP.

## Pre-checks

```cisco
show ip interface brief
show ip route 192.168.1.2
show ip route 172.16.12.2
show ip ospf neighbor
ping 192.168.1.2
ping 172.16.12.2
```

Expected link addresses:

- R6 E0/0: `192.168.1.1/24` to FTD G0/1 (`192.168.1.2/24`).
- R6 E0/1: `172.16.12.1/30` to R9 E0/0 (`172.16.12.2/30`).

## BGP configuration

```cisco
configure terminal
router bgp 65010
 bgp router-id 10.255.255.6
 bgp log-neighbor-changes
 neighbor 192.168.1.2 remote-as 65001
 neighbor 172.16.12.2 remote-as 65030
 address-family ipv4
  neighbor 192.168.1.2 activate
  neighbor 172.16.12.2 activate
 exit-address-family
end
write memory
```

## Explanation

- Local AS is 65010.
- FTD is an eBGP neighbor in AS 65001.
- R9 is an eBGP neighbor in AS 65030.
- R6 does not need a `network` statement for `198.51.100.1/32`; it learns the prefix from R9 and advertises the valid BGP route to its other eBGP peer, FTD.

## Verification

```cisco
show ip bgp summary
show ip bgp 198.51.100.1
show ip route 198.51.100.1
```

Expected route AS_PATH learned from R9: `65030` on R6. When R6 advertises this route to FTD, the AS_PATH received by FTD should include `65010 65030`.

Before FTD BGP is configured, the R9 session should be established; the FTD session will not establish until FTD BGP is enabled and its neighbor is added.

## Existing static route caution

If R6 has an existing static route to Corporate VLAN 10, preserve it until the later route-advertisement test is verified. Do not delete it as part of this initial BGP peer configuration.
