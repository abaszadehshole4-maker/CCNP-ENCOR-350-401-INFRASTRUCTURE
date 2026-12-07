# Topology and Cabling

## Logical topology

```text
SITE A                                                     SITE B

PC-CORP-A                                                  PC-CORP-B
10.10.1.10/24                                               10.10.2.10/24
    | VLAN 10                                                   | VLAN 10
PC-GUEST-A                                                 PC-GUEST-B
192.168.10.10/24                                            192.168.20.10/24
    | VLAN 20                                                   | VLAN 20
   SW1                                                       SW2
    | Gi0/0 trunk                                               | Gi0/0 trunk
    | VLANs 10,20                                               | VLANs 10,20
    |                                                           |
R1 Ethernet0/1                                            R2 Ethernet0/1
  Eth0/1.10 = CORP                                         Eth0/1.10 = CORP
  Eth0/1.20 = GUEST                                        Eth0/1.20 = GUEST

R1 Ethernet0/0  ======================================  R2 Ethernet0/0
               Direct 802.1Q trunk - no middle switch
               VLAN 110 = CORP transit
               VLAN 120 = GUEST transit

R1 Eth0/0.110 = CORP                                  R2 Eth0/0.110 = CORP
R1 Eth0/0.120 = GUEST                                 R2 Eth0/0.120 = GUEST
```

## Physical connections

| Cable | Connect first | Connect second |
|---|---|---|
| 1 | R1 Ethernet0/0 | R2 Ethernet0/0 |
| 2 | R1 Ethernet0/1 | SW1 GigabitEthernet0/0 |
| 3 | SW1 GigabitEthernet0/1 | PC-CORP-A |
| 4 | SW1 GigabitEthernet0/2 | PC-GUEST-A |
| 5 | R2 Ethernet0/1 | SW2 GigabitEthernet0/0 |
| 6 | SW2 GigabitEthernet0/1 | PC-CORP-B |
| 7 | SW2 GigabitEthernet0/2 | PC-GUEST-B |

The switch-port names are examples for an IOSvL2-style switch. Check the actual names in your selected switch image. VPCS devices connect to switch access ports.

## Why the direct R1-R2 link can carry 802.1Q tags

A Layer-2 switch is not mandatory between the routers. An Ethernet link can carry tagged 802.1Q frames directly between two router interfaces. Each router creates subinterfaces with matching VLAN IDs:

- `Ethernet0/0.110` handles VLAN 110 frames for CORP.
- `Ethernet0/0.120` handles VLAN 120 frames for GUEST.

The VLAN ID selects the logical subinterface. The `vrf forwarding` command assigns that subinterface to a routing table. VLAN tagging and VRF membership are separate functions.

## Physical interface count

Each router needs two physical Ethernet interfaces:
- Ethernet0/0: inter-router trunk.
- Ethernet0/1: local switch trunk.

Each physical interface has logical 802.1Q subinterfaces.
