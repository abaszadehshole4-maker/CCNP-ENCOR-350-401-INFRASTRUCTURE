# IP Addressing Plan

## A. FTD and ISP links

| Link | Device/interface | Address | Notes |
|---|---|---|---|
| FTD–R6 | FTD G0/1 (`NEW-ISP1-TO-FTD`) | 192.168.1.2/24 | Actual address reported from FTD |
| FTD–R6 | R6 Ethernet0/0 | 192.168.1.1/24 | Direct eBGP peer link |
| FTD–R10 | FTD G0/2 (`NEW-ISP2-TO-FTD`) | 192.168.2.2/30 | Actual address reported by `show ospf interface` |
| FTD–R10 | R10 Ethernet0/0 | 192.168.2.1/30 | Direct eBGP peer link |

## B. Router transit links

| Link | Device/interface | Address |
|---|---|---|
| R6–R9 | R6 Ethernet0/1 | 172.16.12.1/30 |
| R6–R9 | R9 Ethernet0/0 | 172.16.12.2/30 |
| R10–R9 | R10 Ethernet0/1 | 172.16.29.1/30 |
| R10–R9 | R9 interface toward R10 | 172.16.29.2/30 |

**R9 interface name toward R10:** replace `<R9-interface-to-R10>` in the sample configuration with the actual interface name. The IP assignment is the value used in the lab discussion; verify it with `show ip interface brief`.

## C. R9 destination

| Device | Interface | Address | Purpose |
|---|---|---|---|
| R9 | Loopback0 | 198.51.100.1/32 | Prefix originated by R9 into BGP |

Verify the connected route exists before using the BGP `network` statement:

```cisco
show ip interface brief
show ip route 198.51.100.1
```

## D. FTD internal VLANs (not advertised in BGP during the initial phase)

| FTD interface | Address | Network | Security zone |
|---|---|---|---|
| G0/0.10 | 10.10.10.1/24 | 10.10.10.0/24 | CORPORATE-ZONE |
| G0/0.20 | 10.20.20.1/24 | 10.20.20.0/24 | Use exact Guest zone name shown in FMC |
| G0/0.30 | 10.30.30.1/24 | 10.30.30.0/24 | Use exact Server zone name shown in FMC |

## E. BGP Autonomous Systems and Router IDs

| Device | Local AS | Router ID |
|---|---:|---|
| FTD | 65001 | 10.255.255.1 |
| R6 | 65010 | 10.255.255.6 |
| R10 | 65020 | 10.255.255.10 |
| R9 | 65030 | 10.255.255.9 |

Router IDs are identifiers; they do not have to be assigned to an interface. They must be unique within the routing design.

## F. Addressing safety checklist

- [ ] FTD G0/1 is `192.168.1.2/24`; R6 E0/0 is `192.168.1.1/24`.
- [ ] FTD G0/2 is `192.168.2.2/30`; R10 E0/0 is `192.168.2.1/30`.
- [ ] R6 E0/1 is `172.16.12.1/30`; R9 E0/0 is `172.16.12.2/30`.
- [ ] R10 E0/1 is `172.16.29.1/30`; R9 interface toward R10 is `172.16.29.2/30`.
- [ ] R9 Loopback0 is `198.51.100.1/32`.
- [ ] No subnet overlaps exist.
- [ ] Interface names are verified on the live devices before applying commands.
