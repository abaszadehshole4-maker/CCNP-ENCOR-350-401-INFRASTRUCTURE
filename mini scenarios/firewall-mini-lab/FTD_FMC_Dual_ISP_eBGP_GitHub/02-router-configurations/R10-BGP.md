# R10 BGP Configuration — AS 65020 (ISP2)

## Objective

R10 peers with FTD on `192.168.2.0/30` and with R9 on `172.16.29.0/30`. It receives R9's Loopback0 route and advertises it to FTD through eBGP.

## Pre-checks

```cisco
show ip interface brief
show ip route 192.168.2.2
show ip route 172.16.29.2
show ip ospf neighbor
ping 192.168.2.2
ping 172.16.29.2
```

Expected link addresses:

- R10 E0/0: `192.168.2.1/30` to FTD G0/2 (`192.168.2.2/30`).
- R10 E0/1: `172.16.29.1/30` to R9 (`172.16.29.2/30`).

## BGP configuration

```cisco
configure terminal
router bgp 65020
 bgp router-id 10.255.255.10
 bgp log-neighbor-changes
 neighbor 192.168.2.2 remote-as 65001
 neighbor 172.16.29.2 remote-as 65030
 address-family ipv4
  neighbor 192.168.2.2 activate
  neighbor 172.16.29.2 activate
 exit-address-family
end
write memory
```

## Explanation

- Local AS is 65020.
- FTD is an eBGP neighbor in AS 65001.
- R9 is an eBGP neighbor in AS 65030.
- R10 learns the /32 from R9. It does not need to originate that prefix itself.

## Verification

```cisco
show ip bgp summary
show ip bgp 198.51.100.1
show ip route 198.51.100.1
```

Expected route AS_PATH learned from R9: `65030` on R10. When R10 advertises the prefix to FTD, the AS_PATH received by FTD should include `65020 65030`.

Before FTD BGP is configured, the R9 session should be established; the FTD session will not establish until FTD BGP is enabled and its neighbor is added.
