# IP Addressing Plan

## LAN segments

| Site | VLAN | Subnet | Switch SVI / PC default gateway | Endpoint | Endpoint IP |
|---|---:|---|---|---|---|
| SwitchA | 2 | 192.168.102.128/27 | 192.168.102.129 | PC1 | 192.168.102.131/27 |
| SwitchA | 4 | 192.168.103.160/28 | 192.168.103.171 | PC2 | 192.168.103.173/28 |
| SwitchB | 2 | 192.168.102.160/27 | 192.168.102.161 | PC3 | 192.168.102.162/27 |
| SwitchB | 4 | 192.168.103.176/28 | 192.168.103.177 | PC4 | 192.168.103.178/28 |

## Routed inter-switch link

| Device | Interface | Address |
|---|---|---|
| SwitchA | Port-channel 1 | 192.168.101.10/30 |
| SwitchB | Port-channel 1 | 192.168.101.9/30 |
| Network | | 192.168.101.8/30 |
| Broadcast | | 192.168.101.11 |

## Subnet validation

- `192.168.102.128/27`: usable hosts `.129` through `.158`; broadcast `.159`.
- `192.168.102.160/27`: usable hosts `.161` through `.190`; broadcast `.191`.
- `192.168.103.160/28`: usable hosts `.161` through `.174`; broadcast `.175`.
- `192.168.103.176/28`: usable hosts `.177` through `.190`; broadcast `.191`.
- `192.168.101.8/30`: usable addresses `.9` and `.10`; broadcast `.11`.

All assigned SVI, PC and Port-channel addresses are valid host addresses in their listed subnets and do not overlap.

## Endpoint configuration

Configure each PC with its IP address, mask and default gateway from the table. No DNS server is required for basic IP reachability tests; use IP addresses for the initial ping tests.
