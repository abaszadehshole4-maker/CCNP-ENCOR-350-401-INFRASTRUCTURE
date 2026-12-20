# 01 – Topology and addressing

## Objective

Build two independent routed paths from FTD to R9's Loopback0:

- Path 1: FTD → R6 → R9
- Path 2: FTD → R10 → R9

OSPF Area 0 runs over all three routers and both FTD outside links. The same remote prefix, `198.51.100.1/32`, is reachable over both paths.

## Physical connections

| Link | Endpoint A | Endpoint B |
|---|---|---|
| ISP1 path, FTD–R6 | FTD G0/1 `192.168.1.2/24` | R6 Ethernet0/0 `192.168.1.1/24` |
| Path 1 transit, R6–R9 | R6 Ethernet0/1 `172.16.12.1/30` | R9 Ethernet0/0 `172.16.12.2/30` |
| ISP2 path, FTD–R10 | FTD G0/2 `192.168.2.2/30` | R10 Ethernet0/0 `192.168.2.1/30` |
| Path 2 transit, R10–R9 | R10 Ethernet0/1 `172.16.29.1/30` | R9 `<interface-to-R10>` `172.16.29.2/30` |
| Remote test destination | R9 Loopback0 | `198.51.100.1/32` |

> The exact R9 interface name for the R10 transit link was not given. Substitute the actual interface name only where an interface-specific command is required. The OSPF `network` statement below uses the subnet and does not require the interface name.

## FTD logical interface names and security zones

| Physical interface | FMC logical name | IP | Security Zone |
|---|---|---|---|
| G0/1 | `NEW-ISP1-TO-FTD` | `192.168.1.2/24` | `OUTSIDE-ZONE-FTD1` |
| G0/2 | `NEW-ISP2-TO-FTD` | `192.168.2.2/30` | `OUTSIDE2-ZONE` |

The ECMP Traffic Zone is named `ECMP-WAN-PATHS`. It is a routing construct and is not the same thing as either Security Zone above.

## Internal FTD VLAN gateways

| VLAN | FTD subinterface | Gateway | Subnet |
|---:|---|---|---|
| 10 | G0/0.10 | `10.10.10.1` | `10.10.10.0/24` |
| 20 | G0/0.20 | `10.20.20.1` | `10.20.20.0/24` |
| 30 | G0/0.30 | `10.30.30.1` | `10.30.30.0/24` |

## OSPF process and router IDs

| Device | Local OSPF process | Router ID | Area |
|---|---:|---|---:|
| FTD | 1 | `10.255.255.1` | 0 |
| R6 | 10 | `10.255.255.6` | 0 |
| R9 | 10 | `10.255.255.9` | 0 |
| R10 | 10 | `10.255.255.10` | 0 |

OSPF process numbers are locally significant. The FTD process number need not equal the IOS process number.

## Diagram (Mermaid)

```mermaid
flowchart TD
  FTD[FTD / Global VR\nRID 10.255.255.1]
  R6[R6\nRID 10.255.255.6]
  R10[R10\nRID 10.255.255.10]
  R9[R9\nRID 10.255.255.9]
  L0[Loopback0\n198.51.100.1/32]
  FTD -- G0/1 192.168.1.2/24 ↔ E0/0 192.168.1.1/24 --> R6
  FTD -- G0/2 192.168.2.2/30 ↔ E0/0 192.168.2.1/30 --> R10
  R6 -- E0/1 172.16.12.1/30 ↔ E0/0 172.16.12.2/30 --> R9
  R10 -- E0/1 172.16.29.1/30 ↔ R9 172.16.29.2/30 --> R9
  R9 --> L0
```

## Pre-flight checklist

- [ ] FTD G0/1 is enabled and `192.168.1.2/24` is up.
- [ ] R6 Ethernet0/0 is up at `192.168.1.1/24`.
- [ ] FTD G0/2 is enabled and `192.168.2.2/30` is up.
- [ ] R10 Ethernet0/0 is up at `192.168.2.1/30`.
- [ ] R6–R9 transit ping succeeds.
- [ ] R10–R9 transit ping succeeds.
- [ ] R9 Loopback0 is up/up with `198.51.100.1/32`.
- [ ] Both FTD outside interfaces are routed interfaces in the Global virtual router.
- [ ] Both FTD outside interfaces have logical names.
