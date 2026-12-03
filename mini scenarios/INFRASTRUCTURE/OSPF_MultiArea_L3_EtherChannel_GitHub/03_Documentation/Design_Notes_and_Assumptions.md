# Design Notes and Assumptions

## Assumptions

- SwitchA and SwitchB are Layer 3-capable Cisco IOS switches.
- The switches have interfaces named FastEthernet0/1 through FastEthernet0/4. Adapt interface names if the EVE-NG image uses GigabitEthernet or another naming convention.
- Fa0/1 and Fa0/2 on both switches support LACP and can form a routed EtherChannel.
- All physical EtherChannel member ports have compatible speed, duplex and Layer 2/3 settings.
- There is no separate router or external default route in this lab.
- Endpoint addressing is static for predictable learning and troubleshooting.

## OSPF area allocation

| Switch | Interface / network | OSPF area |
|---|---|---:|
| SwitchA | Port-channel1 192.168.101.8/30 | 0 |
| SwitchA | VLAN 2 192.168.102.128/27 | 102 |
| SwitchA | VLAN 4 192.168.103.160/28 | 102 |
| SwitchB | Port-channel1 192.168.101.8/30 | 0 |
| SwitchB | VLAN 2 192.168.102.160/27 | 103 |
| SwitchB | VLAN 4 192.168.103.176/28 | 103 |

## Why Port-channel1 uses point-to-point OSPF network type

There are exactly two OSPF routers on this routed link. Configuring `ip ospf network point-to-point` avoids DR/BDR election on the link and makes the expected adjacency easier to understand. Both ends must use compatible OSPF network-type settings.

## No internet/default route

This topology provides internal routing between the four LANs only. It does not configure NAT, internet access or a default route. `Gateway of last resort is not set` is expected in this isolated lab.

## Optional enhancements (not part of the baseline)

- Add a third Layer 3 switch or router to practise more complex OSPF adjacency and path selection.
- Add OSPF authentication.
- Add summarization at the ABRs if the chosen IOS platform and design support the intended summary behaviour.
- Add DHCP relay and a central DHCP server in a separate exercise.
- Add redundant routed links and compare OSPF path selection.
