# Learning Objectives

By completing this lab, you should be able to:

1. Create VLAN 2 and VLAN 4 on Layer 3 switches.
2. Assign end-device ports to the correct access VLAN.
3. Configure and verify SVIs as default gateways.
4. Enable Layer 3 routing with `ip routing`.
5. Configure a two-link LACP EtherChannel.
6. Convert the EtherChannel into a routed Layer 3 Port-channel.
7. Assign an IPv4 /30 address to the routed Port-channel.
8. Configure OSPF Area 0 and two non-backbone areas.
9. Identify the ABR role on each switch.
10. Explain why OSPF adjacency is formed only over the routed Port-channel in this topology.
11. Interpret intra-area and inter-area routes in the routing table.
12. Troubleshoot Layer 1/2, EtherChannel, SVI, IP addressing and OSPF issues in a logical order.

## Concepts to be able to explain

- An SVI provides the Layer 3 default gateway for a VLAN on a multilayer switch.
- `ip routing` enables IPv4 routing between SVIs and routed interfaces.
- LACP negotiates the bundling of compatible physical links into one logical EtherChannel.
- A Layer 3 Port-channel is a routed interface; it does not trunk user VLANs.
- OSPF Area 0 is the backbone area.
- An ABR has interfaces in Area 0 and at least one other area and exchanges inter-area routing information.
- `passive-interface` prevents OSPF neighbor formation on user-facing interfaces while still allowing their connected networks to be advertised when matched by OSPF.
- OSPF area IDs and VLAN IDs are separate identifiers.
