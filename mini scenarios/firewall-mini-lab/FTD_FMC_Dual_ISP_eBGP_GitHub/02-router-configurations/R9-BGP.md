# R9 BGP Configuration — AS 65030

## Objective

R9 is the origin router for the remote test prefix `198.51.100.1/32`. It peers with R6 and R10 and advertises only Loopback0 in the initial lab.

## Pre-checks

```cisco
show ip interface brief
show ip route 198.51.100.1
show ip ospf neighbor
ping 172.16.12.1
ping 172.16.29.1
```

Expected connected links:

- R9 E0/0: `172.16.12.2/30` toward R6.
- R9 interface toward R10: `172.16.29.2/30` (replace the interface label in your topology if different).
- R9 Loopback0: `198.51.100.1/32`.

## BGP configuration

```cisco
configure terminal
router bgp 65030
 bgp router-id 10.255.255.9
 bgp log-neighbor-changes
 neighbor 172.16.12.1 remote-as 65010
 neighbor 172.16.29.1 remote-as 65020
 address-family ipv4
  network 198.51.100.1 mask 255.255.255.255
  neighbor 172.16.12.1 activate
  neighbor 172.16.29.1 activate
 exit-address-family
end
write memory
```

## Explanation

- `router bgp 65030`: starts the BGP process in R9's AS.
- `bgp router-id`: sets a stable unique BGP identifier.
- `neighbor ... remote-as`: identifies the two external BGP peers.
- `network 198.51.100.1 mask 255.255.255.255`: originates the /32 only if an exact matching route exists in R9's routing table.
- `neighbor ... activate`: enables IPv4 unicast exchange with each neighbor.

## Verification

```cisco
show ip bgp summary
show ip bgp 198.51.100.1
show ip route 198.51.100.1
```

Before FTD BGP is configured, the R6 and R10 peers should be the relevant established sessions. The `State/PfxRcd` column should show a prefix count (normally 0 or 1 depending on whether any other prefixes are configured). R9 originates the loopback route; it does not need to learn it from another router.

## Notes

Do not redistribute OSPF into BGP on R9 for the base exercise. Keep the existing OSPF configuration.
