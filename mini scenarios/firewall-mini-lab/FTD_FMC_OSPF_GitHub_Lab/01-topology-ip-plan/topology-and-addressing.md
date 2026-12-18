# 01 — Topology and IP Addressing

## Scenario 1: Two upstream routers in series

```text
          Corporate VLAN 10     10.10.10.0/24
          Guest VLAN 20         10.20.20.0/24
          Server VLAN 30        10.30.30.0/24
                    |
          FTD G0/0.10 / .20 / .30
          FTD physical parent G0/0 has no IP / no zone
                    |
          FTD G0/1 — 192.168.1.2/24
                    |
          R6 Ethernet0/0 — 192.168.1.1/24
          R6 Ethernet0/1 — 172.16.12.1/30
                    |
          R9 Ethernet0/0 — 172.16.12.2/30
          R9 Loopback0 — 198.51.100.1/32
```

The logical path for the remote loopback is:

`FTD -> R6 -> R9 -> Loopback0 198.51.100.1/32`

## Address and interface plan

| Device | Interface | Address | Purpose |
|---|---|---:|---|
| FTD | G0/0 | No IP | Physical parent for VLAN subinterfaces |
| FTD | G0/0.10 | 10.10.10.1/24 | Corporate VLAN 10 gateway |
| FTD | G0/0.20 | 10.20.20.1/24 | Guest VLAN 20 gateway |
| FTD | G0/0.30 | 10.30.30.1/24 | Server VLAN 30 gateway |
| FTD | G0/1 | 192.168.1.2/24 | Outside / R6 transit-facing interface |
| R6 | Ethernet0/0 | 192.168.1.1/24 | FTD-facing link |
| R6 | Ethernet0/1 | 172.16.12.1/30 | R9-facing transit link |
| R9 | Ethernet0/0 | 172.16.12.2/30 | R6-facing transit link |
| R9 | Loopback0 | 198.51.100.1/32 | Remote OSPF test destination |

**Important:** Do not confuse the two transit networks. FTD–R6 is `/24`; R6–R9 is `/30`.

## FMC security zones (use the actual names already present)

| Interface | Security zone / role |
|---|---|
| G0/0 | Parent only; no IP and no zone |
| G0/0.10 | `CORPORATE-ZONE` |
| G0/0.20 | Existing Guest zone assigned to this subinterface |
| G0/0.30 | Existing Server zone assigned to this subinterface |
| G0/1 | `OUTSIDE-ZONE-FTD1` (as reported by the user) |
| Management0/0 | Existing FMC management path; do not alter for this lab |

The actual device name in FMC is `FTD`. The NAT policy name previously used was `FTD1-NAT-POLICY`. These labels can differ; select the actual managed device `FTD` when deploying.

## OSPF process identifiers

| Device | Local process ID | Router ID | Area |
|---|---:|---|---:|
| R6 | 10 | 10.255.255.6 | 0 |
| R9 | 10 | 10.255.255.9 | 0 |
| FTD | 1 | 10.255.255.1 | 0 |

OSPF process IDs do not need to match between different routers. Router IDs must be unique in the OSPF domain.

## Confirmed vs pending

**Reported as completed:** R6–R9 link ping; R6–R9 OSPF adjacency FULL; FTD has an entry for R9 Loopback0 after FMC OSPF configuration.

**Verify before proceeding:** exact R6/R9 interface names and IPs from `show ip interface brief`; FTD OSPF neighbor state; route code and next hop for `198.51.100.1/32`; current static route on R6 for Corporate.
