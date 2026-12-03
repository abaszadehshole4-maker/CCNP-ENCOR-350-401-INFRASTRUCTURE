# Changelog

## 1.0 - Initial consolidated lab package

- Organized the scenario into four main folders.
- Corrected overlapping / same-subnet LAN assumptions for a routed inter-switch EtherChannel.
- Assigned unique LAN subnets to each switch-side VLAN segment.
- Defined a site-based multi-area OSPF design: Area 102 on SwitchA, Area 103 on SwitchB, Area 0 on the routed Port-channel.
- Added baseline SwitchA and SwitchB IOS configurations.
- Added endpoint IP settings, objectives, topology, verification steps and evidence placeholders.
- Runtime verification remains pending until tested in EVE-NG.
