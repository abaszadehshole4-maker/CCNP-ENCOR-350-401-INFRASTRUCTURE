# Cisco VRF-Lite with 802.1Q Trunks and Controlled Route Leaking

A practical EVE-NG/GNS3 portfolio lab using two Cisco routers, two Layer-2 switches, and four VPCS clients.

## What this lab demonstrates

1. Create two isolated IPv4 routing instances: `CORP` and `GUEST`.
2. Carry both VRFs over one direct R1-R2 Ethernet link using 802.1Q subinterfaces.
3. Carry both local-site LAN VLANs over one router-to-switch trunk at each site.
4. Configure static routes within each VRF for inter-site reachability.
5. Verify same-VRF connectivity and cross-VRF isolation.
6. Selectively leak remote-site static routes between VRFs with Cisco `route-replicate` and route maps.
7. Verify selected cross-VRF communication after route leaking.

## Topology at a glance

- R1 `Ethernet0/0` <-> R2 `Ethernet0/0`: direct router-to-router 802.1Q link.
  - VLAN 110 = CORP transit.
  - VLAN 120 = GUEST transit.
- R1 `Ethernet0/1` <-> SW1 `Gi0/0`: Site A LAN trunk.
  - VLAN 10 = CORP LAN.
  - VLAN 20 = GUEST LAN.
- R2 `Ethernet0/1` <-> SW2 `Gi0/0`: Site B LAN trunk.
  - VLAN 10 = CORP LAN.
  - VLAN 20 = GUEST LAN.
- Each switch connects one CORP VPCS and one GUEST VPCS.
- No switch is placed between R1 and R2 on the direct transit link.

## Five project folders

1. `01_Topology_and_Addressing` - diagram, cabling, IP/VLAN plan.
2. `02_Switch_and_VPCS_Configurations` - SW1, SW2 and four VPCS commands.
3. `03_Router_Configurations` - preflight checks and complete base R1/R2 VRF-Lite configuration.
4. `04_Route_Leaking_and_Verification` - route-replication compatibility check, R1/R2 route maps, `route-replicate`, test plan, troubleshooting and rollback.
5. `05_GitHub_Evidence` - screenshot list and repository description.

## Platform compatibility

The base lab uses common Cisco IOS/IOS XE VRF and 802.1Q subinterface syntax, but exact interface names and feature support depend on the router image.

The route-leaking extension uses Cisco IOS XE `route-replicate` to copy selected **static** routes from one VRF into another. Cisco documents Route Replication for static, EIGRP and OSPF routes, with optional route maps to filter prefixes.

Before configuring the leak, verify that your exact router image accepts the static protocol option:

```cisco
configure terminal
vrf definition CORP
 address-family ipv4
  route-replicate from vrf GUEST unicast ?
end
```

Continue only if `static` is listed. The earlier CLI test showed that `route-replicate` is recognized; this second check confirms that static routes are a supported source on the exact image. If `static` is not offered, stop and check `show version`; do not paste the route-leaking configuration blindly.

## Expected outcomes

### Phase 1 - Before route leaking

- PC-CORP-A `10.10.1.10` <-> PC-CORP-B `10.10.2.10`: succeeds.
- PC-GUEST-A `192.168.10.10` <-> PC-GUEST-B `192.168.20.10`: succeeds.
- PC-CORP-A <-> PC-GUEST-A: fails (no same-site cross-VRF route).
- PC-CORP-B <-> PC-GUEST-B: fails (no same-site cross-VRF route).

### Phase 2 - After controlled route leaking

The route maps select only the remote-site LAN static routes:
- R1 leaks `192.168.20.0/24` from GUEST into CORP, and `10.10.2.0/24` from CORP into GUEST.
- R2 leaks `192.168.10.0/24` from GUEST into CORP, and `10.10.1.0/24` from CORP into GUEST.

Expected:
- PC-CORP-A <-> PC-GUEST-B: succeeds (selected remote prefixes).
- PC-GUEST-A <-> PC-CORP-B: succeeds (selected remote prefixes).
- Same-site cross-VRF tests remain unsuccessful because local connected routes are not selected for replication.

Route leaking changes routing reachability. It is not a substitute for an ACL or firewall policy that controls applications or traffic.

## Safe lab practice

- Confirm actual interface names before pasting configurations.
- Assign `vrf forwarding` before `ip address`; assigning an interface to a VRF can remove an existing IP address.
- Do not use the example subnets if they overlap another active lab.
- Save configuration after each successful stage.
- Keep a copy of the pre-lab configuration if using previously configured devices.

## Official reference

Cisco - Configure Route Leaking with Route Replication Feature:
https://www.cisco.com/c/en/us/support/docs/ip/interior-gateway-protocol-igp/226098-configure-route-leaking-with-route.html

Cisco documents that replicated routes appear with a `+` indicator in the routing table and that route maps can filter which prefixes are replicated.
