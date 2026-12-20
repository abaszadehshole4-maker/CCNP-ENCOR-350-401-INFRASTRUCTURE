# IOS configuration notes

## Why the network statements look different

A Cisco IOS OSPF `network` command uses a wildcard mask, not a subnet mask:

- `/24` = subnet mask `255.255.255.0`, wildcard `0.0.0.255`.
- `/30` = subnet mask `255.255.255.252`, wildcard `0.0.0.3`.
- A single `/32` loopback uses wildcard `0.0.0.0`.

## Why use OSPF on R6, R9 and R10?

The two FTD paths converge at R9. R6 and R10 each learn the R9 loopback and advertise it toward FTD. R9 also learns the internal VLAN routes from FTD when connected-route redistribution is configured.

## Router ID

Router IDs are unique 32-bit identifiers. They do not have to be assigned to an interface, but must be unique within the OSPF domain.

## Commands to check adjacency and routes

```cisco
show ip ospf neighbor
show ip ospf interface
show ip route ospf
show ip route 198.51.100.1
show ip route 10.10.10.0
show ip route 10.20.20.0
show ip route 10.30.30.0
```

## Expected neighbor relationships

| Device | Expected OSPF neighbors | Expected state |
|---|---|---|
| FTD | R6 `10.255.255.6`; R10 `10.255.255.10` | FULL |
| R6 | FTD `10.255.255.1`; R9 `10.255.255.9` | FULL |
| R10 | FTD `10.255.255.1`; R9 `10.255.255.9` | FULL |
| R9 | R6 `10.255.255.6`; R10 `10.255.255.10` | FULL |

Depending on broadcast network DR/BDR election and platform output, the neighbor table includes the peer's interface address and router ID. FULL is the desired adjacency state for these point-to-point lab relationships; the outside segments in the actual configuration were displayed as BROADCAST and elected DR/BDR.
