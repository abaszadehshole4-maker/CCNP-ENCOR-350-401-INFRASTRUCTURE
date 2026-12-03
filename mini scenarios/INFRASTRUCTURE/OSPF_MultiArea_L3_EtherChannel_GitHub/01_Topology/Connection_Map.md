# Topology and Connections

## Physical connections

| Device A | Interface | Device B | Interface | Purpose |
|---|---|---|---|---|
| PC1 | Ethernet | SwitchA | Fa0/3 | Access port in VLAN 2 |
| PC2 | Ethernet | SwitchA | Fa0/4 | Access port in VLAN 4 |
| PC3 | Ethernet | SwitchB | Fa0/3 | Access port in VLAN 2 |
| PC4 | Ethernet | SwitchB | Fa0/4 | Access port in VLAN 4 |
| SwitchA | Fa0/1 | SwitchB | Fa0/1 | LACP member of routed Port-channel 1 |
| SwitchA | Fa0/2 | SwitchB | Fa0/2 | LACP member of routed Port-channel 1 |

## Logical topology

```mermaid
flowchart TB
  subgraph A[Site A - OSPF Area 102]
    PC1[PC1\n192.168.102.131/27\nGW 192.168.102.129] ---|Fa0/3 - VLAN 2| SA[SwitchA\nSVI VLAN 2: 192.168.102.129/27\nSVI VLAN 4: 192.168.103.171/28]
    PC2[PC2\n192.168.103.173/28\nGW 192.168.103.171] ---|Fa0/4 - VLAN 4| SA
  end
  subgraph BB[OSPF backbone - Area 0]
    PO[Layer 3 LACP EtherChannel\nPort-channel 1\n192.168.101.10/30 - 192.168.101.9/30]
  end
  subgraph B[Site B - OSPF Area 103]
    SB[SwitchB\nSVI VLAN 2: 192.168.102.161/27\nSVI VLAN 4: 192.168.103.177/28] ---|Fa0/3 - VLAN 2| PC3[PC3\n192.168.102.162/27\nGW 192.168.102.161]
    SB ---|Fa0/4 - VLAN 4| PC4[PC4\n192.168.103.178/28\nGW 192.168.103.177]
  end
  SA ---|Fa0/1 + Fa0/2 / LACP| PO
  PO ---|Fa0/1 + Fa0/2 / LACP| SB
```

## Area design

- **Area 0:** The routed Port-channel 1 link between SwitchA and SwitchB.
- **Area 102:** SwitchA's two local SVI networks (VLAN 2 and VLAN 4).
- **Area 103:** SwitchB's two local SVI networks (VLAN 2 and VLAN 4).

SwitchA and SwitchB are ABRs because each participates in Area 0 and one non-backbone area.

> VLAN IDs and OSPF area IDs are different concepts. VLAN 2 does not have to map to OSPF Area 2, and VLAN 4 does not have to map to OSPF Area 4.
