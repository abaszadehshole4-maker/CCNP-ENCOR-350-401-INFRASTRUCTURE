# 03 — FMC/FTD OSPF Configuration and Connected Redistribution

**Device:** FMC-managed FTD whose device name in FMC is `FTD`  
**Software:** FMC/FTD 7.3 (verify exact maintenance release)  
**OSPF process:** 1  
**Router ID:** 10.255.255.1  
**Area:** 0

## A. Configure the FTD–R6 OSPF adjacency

### A1. Create the network object used by the OSPF Area configuration

Navigate to:

`Objects > Object Management > Network > Add Network`

Create:

| Field | Value |
|---|---|
| Name | `OSPF-FTD-R6-LINK` |
| Type | Network |
| Network | `192.168.1.0/24` |
| Description | FTD G0/1 to R6 Ethernet0/0 |

Do not use `/30` here. `/30` belongs only to the R6–R9 link `172.16.12.0/30`.

### A2. Configure OSPF Process 1

1. Go to `Devices > Device Management`.
2. Edit the managed device named `FTD`.
3. Select `Routing`.
4. Select `OSPF`.
5. Enable/check `Process 1`.
6. Set the OSPF role to `ASBR` for the final connected-redistribution design. If completing only the adjacency stage first, `Internal` can be used temporarily, then changed to `ASBR` before redistribution.
7. Open `Advanced` beside the OSPF role.
8. Set Router ID selection to `IP Address` and enter `10.255.255.1`.
9. Add an Area entry.
10. Set OSPF Process `1`, Area ID `0`, Area Type `Normal`.
11. Under Available Network, select `OSPF-FTD-R6-LINK` and add it to the selected networks.
12. Leave authentication disabled/None for this isolated first lab unless you intentionally configure matching authentication on R6.
13. Save the Routing page.
14. Deploy to device `FTD`.

### A3. Verify FTD sees R6

On FTD Diagnostic CLI:

```text
show ospf neighbor
show route 198.51.100.1
show route ospf
```

Expected: an OSPF neighbor for R6 (router ID `10.255.255.6`) and an OSPF route to `198.51.100.1/32` via `192.168.1.1`. Confirm the route code is `O`; do not rely only on seeing the prefix in the table.

## B. Build a prefix list for the three FTD VLAN networks

The VLAN networks are directly connected to FTD:

- Corporate: `10.10.10.0/24` on G0/0.10
- Guest: `10.20.20.0/24` on G0/0.20
- Server: `10.30.30.0/24` on G0/0.30

Create an IPv4 Prefix List:

1. Navigate to `Objects > Object Management > Prefix Lists > IPv4 Prefix List`.
2. Click `Add Prefix List`.
3. Name it `PL-OSPF-FTD-VLANS`.
4. Add three entries:

| Sequence | Action | Prefix |
|---:|---|---|
| 10 | Allow | 10.10.10.0/24 |
| 20 | Allow | 10.20.20.0/24 |
| 30 | Allow | 10.30.30.0/24 |

5. Leave minimum/maximum prefix-length overrides unset for exact prefix matching, unless the FMC UI requires a value. If it requires a value, use the exact /24 length according to the displayed field behavior.
6. Save.

Do not add `192.168.1.0/24` to this prefix list. That network participates in Area 0 directly; it is not one of the internal VLAN routes being redistributed.

## C. Create a route map that permits only those VLAN routes

1. Navigate to `Objects > Object Management > Route Map`.
2. Click `Add Route Map`.
3. Name it `RM-OSPF-CONNECTED-VLANS`.
4. Add a route-map entry with sequence `10`.
5. Set Redistribution to `Allow`.
6. Open `Match Clauses`.
7. Select `IPv4 > Address`.
8. Choose `Prefix List` as the match-object type.
9. Select `PL-OSPF-FTD-VLANS` and add it to the selected list.
10. Do not configure Set Clauses for this lab.
11. Save the route map.

Interpretation: the route map permits only connected routes whose prefixes match the three-entry prefix list. It filters the connected routes offered to OSPF redistribution.

## D. Configure Connected redistribution into OSPF Process 1

1. Navigate to `Devices > Device Management`.
2. Edit device `FTD`.
3. Select `Routing > OSPF`.
4. Confirm Process 1 is enabled.
5. Set OSPF Role to `ASBR`.
6. Locate `Redistribution` and click `Add`.
7. Set OSPF Process to `1`.
8. Set Route Type to `Connected`.
9. Under Optional settings, enable `Subnets` so the /24 VLAN networks are eligible for redistribution.
10. Set Metric Value to `20` for a predictable lab value (or record the configured default if your UI differs).
11. Set Metric Type to `2` (E2) for this lab.
12. Select Route Map `RM-OSPF-CONNECTED-VLANS`.
13. Confirm the selected route map is visible in the redistribution entry.
14. Click OK, then Save on the Routing page.
15. Deploy to the actual managed device `FTD`.

**Why ASBR?** FTD is taking connected routes and injecting them into the OSPF domain as external OSPF routes. A router performing this redistribution is an Autonomous System Boundary Router.

**Why Subnets?** The three internal networks are /24 subnets. Enabling Subnets ensures that subnet routes are eligible for redistribution rather than limiting redistribution to classful network behavior.

**Why E2?** OSPF external type 2 uses the configured external metric as the principal metric; the external metric does not accumulate the internal path cost in the same manner as E1. E2 is a common simple choice for this lab. E1 is also valid if you specifically want to include internal OSPF cost in the external route calculation.

## E. What should happen after deployment

- R6 should receive the three VLAN prefixes as OSPF external routes, normally shown as `O E2`.
- R9 should also learn those prefixes through R6, normally shown as `O E2`.
- FTD should continue to learn R9 Loopback0 `198.51.100.1/32` through OSPF.

The Corporate static route previously configured on R6 may remain preferred in R6's routing table because static routes normally have a lower administrative distance than OSPF. That does not automatically mean the external LSA was not received. Inspect the OSPF external database and R9's routing table before deciding whether to remove the static route.
