# GitHub Screenshot Checklist

## Topology and initial configuration
- [ ] `01_EVE_Topology_Full.png` - R1, R2, SW1, SW2, four VPCS nodes and all links.
- [ ] `02_R1_Interfaces.png` - `show ip interface brief`.
- [ ] `03_R2_Interfaces.png` - `show ip interface brief`.
- [ ] `04_SW1_VLANs_Trunk.png` - `show vlan brief` and `show interfaces trunk`.
- [ ] `05_SW2_VLANs_Trunk.png` - `show vlan brief` and `show interfaces trunk`.
- [ ] `06_R1_VRFs.png` - `show vrf`.
- [ ] `07_R2_VRFs.png` - `show vrf`.
- [ ] `08_R1_CORP_Routing_Table.png` - `show ip route vrf CORP`.
- [ ] `09_R1_GUEST_Routing_Table.png` - `show ip route vrf GUEST`.

## Phase 1 - same-VRF reachability and isolation
- [ ] `10_CORP_Site_to_Site_Ping.png` - successful CORP ping.
- [ ] `11_GUEST_Site_to_Site_Ping.png` - successful GUEST ping.
- [ ] `12_Cross_VRF_Blocked_Before_Leak.png` - cross-VRF tests fail.

## Phase 2 - route replication
- [ ] `13_Static_Route_Replication_Support.png` - CLI help showing `static` option.
- [ ] `14_R1_Route_Maps_and_Replication.png` - R1 prefix-lists, route-maps and route-replicate.
- [ ] `15_R2_Route_Maps_and_Replication.png` - R2 prefix-lists, route-maps and route-replicate.
- [ ] `16_Replicated_Routes_CORP_GUEST.png` - route tables showing replicated prefixes.
- [ ] `17_Selected_Cross_VRF_Ping_After_Leak.png` - selected remote cross-VRF pings succeed.
- [ ] `18_Unselected_Same_Site_Still_Isolated.png` - unselected local cross-VRF tests remain unsuccessful.

Before publishing, hide passwords, credentials, private keys, public IPs if sensitive, and personal details.
