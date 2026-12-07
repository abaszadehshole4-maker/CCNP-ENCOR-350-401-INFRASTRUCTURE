# Addressing and VLAN Table

## Inter-router transit VLANs

| VLAN | Purpose | VRF | R1 | R2 | Subnet |
|---:|---|---|---|---|---|
| 110 | CORP transit | CORP | 172.16.110.1/30 | 172.16.110.2/30 | 172.16.110.0/30 |
| 120 | GUEST transit | GUEST | 172.16.120.1/30 | 172.16.120.2/30 | 172.16.120.0/30 |

## LAN VLANs

| Site | VLAN | VRF | Router gateway | VPCS |
|---|---:|---|---|---|
| A | 10 | CORP | R1 `10.10.1.1/24` | PC-CORP-A `10.10.1.10/24` |
| A | 20 | GUEST | R1 `192.168.10.1/24` | PC-GUEST-A `192.168.10.10/24` |
| B | 10 | CORP | R2 `10.10.2.1/24` | PC-CORP-B `10.10.2.10/24` |
| B | 20 | GUEST | R2 `192.168.20.1/24` | PC-GUEST-B `192.168.20.10/24` |

## Default gateways

- PC-CORP-A: `10.10.1.1`
- PC-GUEST-A: `192.168.10.1`
- PC-CORP-B: `10.10.2.1`
- PC-GUEST-B: `192.168.20.1`

All subnets are example private IPv4 networks. Check for overlap with other active labs before use.
