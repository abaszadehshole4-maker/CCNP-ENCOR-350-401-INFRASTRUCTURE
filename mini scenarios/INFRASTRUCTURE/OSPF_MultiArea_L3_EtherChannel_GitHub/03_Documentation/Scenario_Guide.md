# Scenario Guide: OSPF Multi-Area with Layer 3 EtherChannel

## 1. Business / technical scenario

A small enterprise has two Layer 3 access/distribution switches, SwitchA and SwitchB. Each switch serves two user segments (VLAN 2 and VLAN 4). The switches are interconnected by two physical links bundled with LACP into one routed EtherChannel. The routed Port-channel forms the OSPF Area 0 backbone link. Each site's two local VLAN subnets are advertised in a separate non-backbone OSPF area.

The goal is to provide routed connectivity between all four user PCs while practising VLANs, SVIs, inter-VLAN routing, LACP, Layer 3 EtherChannel, OSPF adjacency, multi-area routing and ABR behaviour.

## 2. Design summary

- SwitchA is the Area 102 switch and has router ID `1.1.1.1`.
- SwitchB is the Area 103 switch and has router ID `2.2.2.2`.
- Port-channel 1 is a routed Layer 3 interface, not a trunk.
- Port-channel 1 uses `192.168.101.8/30` and belongs to OSPF Area 0.
- SwitchA's VLAN 2 and VLAN 4 SVI networks belong to Area 102.
- SwitchB's VLAN 2 and VLAN 4 SVI networks belong to Area 103.
- Each switch is an OSPF ABR between its local area and Area 0.

## 3. Why the original addressing needed to change

The original design placed PC1 and PC3 in the same subnet (`192.168.102.128/27`) but gave them different local gateway addresses on two switches. It also specified a routed Layer 3 EtherChannel between the switches.

A routed Port-channel does not carry VLAN broadcasts or extend a VLAN between switches. Two hosts in the same IP subnet on opposite sides of a router will attempt to reach each other directly using ARP, rather than send traffic to their gateways. Since the Layer 3 Port-channel separates the broadcast domains, that arrangement is inconsistent without an additional Layer 2 extension or a different gateway architecture.

This corrected lab keeps the routed EtherChannel and gives each switch's local VLAN segment its own unique subnet:

- SwitchA VLAN 2: `192.168.102.128/27`
- SwitchB VLAN 2: `192.168.102.160/27`
- SwitchA VLAN 4: `192.168.103.160/28`
- SwitchB VLAN 4: `192.168.103.176/28`

The VLAN IDs can be reused locally. Reusing the same VLAN number does not mean the VLAN is extended across a routed link.

## 4. Why the OSPF areas are site-based

Area 0 is the routed inter-switch connection. SwitchA advertises its two directly connected LANs in Area 102. SwitchB advertises its two directly connected LANs in Area 103. This gives each switch one local non-backbone area and the backbone, making each an ABR.

This is clearer than placing separate, unconnected LAN segments into the same non-backbone area on both switches. The OSPF area number is independent of the VLAN number; there is no requirement that VLAN 2 use Area 2 or VLAN 4 use Area 4.

## 5. Build sequence

1. Add two Layer 3-capable switches and four PCs to EVE-NG.
2. Connect PC1 to SwitchA Fa0/3 and PC2 to SwitchA Fa0/4.
3. Connect PC3 to SwitchB Fa0/3 and PC4 to SwitchB Fa0/4.
4. Connect SwitchA Fa0/1 to SwitchB Fa0/1.
5. Connect SwitchA Fa0/2 to SwitchB Fa0/2.
6. Apply the SwitchA configuration.
7. Apply the SwitchB configuration.
8. Configure the endpoint addresses.
9. Verify EtherChannel before troubleshooting OSPF.
10. Verify OSPF adjacency and routes.
11. Test pings between all four PCs.
12. Capture screenshots and add them to the evidence folder.

## 6. Important platform requirement

The switch image must support:

- `ip routing`
- VLAN interfaces / SVIs
- LACP (`channel-group ... mode active`)
- Routed physical interfaces (`no switchport`)
- Routed Port-channel interfaces
- OSPF

Some EVE-NG Layer 2 switch images do not support all these features. If the `no switchport` or `ip routing` commands are unavailable, select a Layer 3 switch image. Do not silently convert the inter-switch Port-channel to a Layer 2 trunk; that would be a different topology and addressing design.

## 7. Expected results (not yet a claim of execution)

- Port-channel 1 is up on both switches.
- Both physical links are bundled in LACP.
- SwitchA and SwitchB form one OSPF FULL adjacency over Port-channel 1.
- SwitchA learns SwitchB's two LAN networks as OSPF inter-area routes.
- SwitchB learns SwitchA's two LAN networks as OSPF inter-area routes.
- All four PCs can ping their own gateway and the other three PCs.
