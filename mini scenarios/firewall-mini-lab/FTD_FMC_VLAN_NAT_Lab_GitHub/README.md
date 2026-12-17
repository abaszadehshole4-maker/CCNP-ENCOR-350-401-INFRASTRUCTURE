# FTD + FMC VLAN NAT Lab (FMC 7.3)

A GitHub-ready lab record for a standalone Cisco Secure Firewall Threat Defense device managed by FMC. The lab separates Corporate, Guest, and Server VLANs on FTD subinterfaces and uses Dynamic PAT on the FTD outside interface.

## Current status

- **Corporate VLAN 10:** user reports this NAT path is working. This is the only VLAN path treated as confirmed in this document.
- **Guest VLAN 20:** the Guest PC can ping its FTD gateway (`10.20.20.1`), but its ping to the R6 loopback was not successful during the last recorded test. ACP and NAT were reported as checked; the end-to-end path is not confirmed.
- **Server VLAN 30:** addressing/interface plan is recorded; end-to-end NAT testing is not confirmed.
- **FTD default route and upstream return routing:** not confirmed as complete. Do not assume a gateway or add duplicate routes.

## Important accuracy notes

1. FTD physical `G0/0` is the parent for the VLAN subinterfaces. It is enabled, has no IP address, and has no security zone in this design.
2. VLAN 10 = Corporate `10.10.10.0/24`; VLAN 20 = Guest `10.20.20.0/24`; VLAN 30 = Server `10.30.30.0/24`. Do not swap these networks.
3. `G0/1` is the FTD outside interface, configured as `192.168.1.2/24` and assigned to the Outside security zone.
4. The Outside zone's displayed name has appeared with slightly different spellings in the conversation. Always use the exact Security Zone object currently assigned to FTD `G0/1`; do not select a similarly named but empty object.
5. The R6 loopback address was mentioned as both `198.51.100.1` and `198.51.100.10`. Verify on R6 before creating the host object or writing an ACP destination.
6. `192.168.1.1` was discussed as a possible ISP next hop, but it was not confirmed. Use it only after confirming the ISP router interface connected to FTD `G0/1`.
7. The old object `INSIDE-NET` was reported to have no network value. Do not use it as an Original Source object. Do not delete old objects until you verify that no other policy references them.

## Folder map

- `01-Topology-and-IP-Plan`: topology, interfaces, VLANs, addressing, and known/unknown values.
- `02-FMC-Objects-and-ACP`: network objects, security-zone checks, and ACP rules.
- `03-FMC-NAT`: step-by-step Manual NAT Dynamic PAT settings for each VLAN.
- `04-Routing-and-Testing`: default route requirements, upstream routes, test plan, and troubleshooting.
- `05-Screenshots-and-Evidence`: screenshot naming checklist and evidence log template.

## Suggested build order

1. Verify interface names, addresses, enablement, and zone membership in FMC.
2. Verify/create network objects using the exact subnets in the IP plan.
3. Verify ACP rules for each intended source VLAN and destination.
4. Verify the Corporate Manual NAT rule; retain it because Corporate is the known working path.
5. Add Guest and Server NAT rules only after checking their network objects and zone memberships.
6. Verify that exactly one intended IPv4 default route exists on FTD through `G0/1`.
7. Confirm ISP and R6 routing; confirm the R6 loopback IP.
8. Deploy, then test one VLAN at a time.

## Safety note

This is a lab guide, not a record that every planned step has been completed. Fields marked **VERIFY** are intentionally left unresolved rather than filled with guessed values. Take screenshots from the live FMC/CLI and add them to the evidence folder before publishing the repository.
