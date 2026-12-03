# OSPF Multi-Area with Layer 3 EtherChannel

A practical EVE-NG lab for two Layer 3 switches connected by an LACP Layer 3 EtherChannel. Each switch provides two local VLAN gateways, and OSPF advertises the local LANs across an Area 0 backbone.

## Lab status

- **Design and addressing:** documented and checked for subnet consistency.
- **Configurations:** baseline Cisco IOS templates are provided.
- **EVE-NG runtime:** not yet verified. Add your own console screenshots and test results after building the lab.

## Four-folder structure

| Folder | Contents |
|---|---|
| `01_Topology` | Topology diagram and connection map |
| `02_Configurations` | SwitchA and SwitchB IOS configurations; endpoint addressing |
| `03_Documentation` | Scenario, design decisions, objectives and learning notes |
| `04_Verification_Evidence` | Verification checklist and a place for your EVE-NG screenshots |

## Scenario in one paragraph

SwitchA and SwitchB are Layer 3 switches. Each switch has two user VLANs, VLAN 2 and VLAN 4, with one access PC in each VLAN. A two-member LACP EtherChannel (Fa0/1 and Fa0/2) is configured as a routed Port-channel 1 using `192.168.101.8/30`. OSPF Area 0 runs across this routed Port-channel. SwitchA advertises its two local LAN subnets in Area 102, while SwitchB advertises its two local LAN subnets in Area 103. Both switches act as ABRs between their local area and Area 0.

## Important design correction

The inter-switch EtherChannel is **Layer 3**, not a Layer 2 trunk. Therefore, the PCs on the two switches cannot use the same IP subnet merely because they use the same VLAN ID. This lab uses a unique subnet for each local VLAN segment on each switch. VLAN IDs 2 and 4 are locally significant here; they do not extend across the routed Port-channel.

## Start here

1. Read `03_Documentation/Scenario_Guide.md`.
2. Check that your EVE-NG switch image supports `ip routing`, SVIs, LACP, and Layer 3 EtherChannel.
3. Build the cabling exactly as shown in `01_Topology/Connection_Map.md`.
4. Apply the baseline configs from `02_Configurations`.
5. Follow `04_Verification_Evidence/Verification_Checklist.md` in order.
6. Save your own screenshots under `04_Verification_Evidence/screenshots/` and update the evidence log.

## Platform notes

The configuration syntax is Cisco IOS-style. Interface names may differ on your EVE-NG image. If your switch image does not support a routed EtherChannel or `no switchport`, use a Layer 3-capable switch image rather than changing the lab to a Layer 2 trunk without revising the design.

## Expected end state

- Port-channel 1 is up and in use on both switches.
- The two physical EtherChannel members are bundled using LACP.
- One OSPF neighbor relationship reaches FULL over Port-channel 1.
- Each switch learns the other switch's two LAN prefixes as OSPF inter-area routes.
- PC1, PC2, PC3 and PC4 can reach one another after their IP settings and gateways are correct.

No claim of successful EVE-NG execution is made until you add the actual command output and ping evidence.
