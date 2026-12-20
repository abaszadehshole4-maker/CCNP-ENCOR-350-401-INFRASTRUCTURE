# Optional phase – advertise the three FTD VLAN networks into OSPF

## Objective

Teach R6, R10 and R9 how to return traffic to the three internal VLANs without relying on separate manually configured static routes for each VLAN.

This phase is distinct from ECMP itself. ECMP shares the equal-cost remote route; redistribution advertises the FTD-connected internal prefixes into OSPF.

## Networks to advertise

| Network | Purpose |
|---|---|
| `10.10.10.0/24` | Corporate VLAN 10 |
| `10.20.20.0/24` | Guest VLAN 20 |
| `10.30.30.0/24` | Server VLAN 30 |

Do not include the FTD outside transit networks in this internal-prefix filter.

## A. Create an IPv4 Prefix List

Navigate to **Objects > Object Management > Prefix Lists > IPv4 Prefix List**.

Create:

- Name: `PL-OSPF-FTD-VLANS`

Add exact entries:

| Sequence | Action | Prefix |
|---:|---|---|
| 10 | Allow | `10.10.10.0/24` |
| 20 | Allow | `10.20.20.0/24` |
| 30 | Allow | `10.30.30.0/24` |

Leave Minimum Prefix Length and Maximum Prefix Length empty if the FMC form uses those fields and the intention is to match only the exact `/24` prefixes. Save.

## B. Create the Route Map

Navigate to **Objects > Object Management > Route Map** and click **Add Route Map**.

- Name: `RM-OSPF-CONNECTED-VLANS`
- Description: Permit only the three internal VLAN networks into OSPF.

Add one entry:

- Sequence: `10`
- Redistribution action: `Allow`
- Open **Match Clauses**.
- Select **IPv4 > Address**.
- Choose **Prefix List** as the match type.
- Select `PL-OSPF-FTD-VLANS`.
- Do not add a Set Clause for this basic filter.
- Save the Route Map.

## C. Configure OSPF redistribution on FTD

In **Devices > Device Management > edit FTD > Routing > Global > OSPF**:

1. Confirm OSPF Process 1 is selected.
2. Set the OSPF role to ASBR if the redistribution workflow requires it.
3. Open **Redistribution** and click **Add**.
4. Select OSPF Process `1`.
5. Set Route Type / Source Protocol to `Connected`.
6. Enable **Subnets** under Optional settings. This is important because the three routes are `/24` subnets within the class-A 10/8 space.
7. Select Route Map `RM-OSPF-CONNECTED-VLANS`.
8. Leave the metric at the documented/default value unless the lab has a deliberate reason to set a specific external metric. If the UI asks for metric type, note the selected E1/E2 choice in your evidence; E2 is commonly used for simple external redistribution labs.
9. Click OK, save the Routing page, and deploy.

FMC's OSPF redistribution page describes Connected as redistributing routes that arise from configured interface IP addresses; those connected routes enter OSPF as external routes. The Subnets option and Route Map restrict the redistribution.

## D. Verify on R6, R10 and R9

Run:

```cisco
show ip route 10.10.10.0
show ip route 10.20.20.0
show ip route 10.30.30.0
show ip ospf database external
```

Expected: the three prefixes appear as OSPF external routes (commonly `O E2` if Type 2 is selected).

## E. Preserve the old Corporate static route until proof exists

R6 previously had a static route for Corporate VLAN 10. Do not remove it until you have confirmed that:

1. FTD is advertising `10.10.10.0/24` into OSPF.
2. R6's OSPF database contains the external LSA.
3. R6 has the OSPF route available after you temporarily remove or administratively neutralize the static route in a controlled test.
4. R9 learns the return route through R6.

A static route may hide the OSPF route in the RIB because it has a lower administrative distance. Check the OSPF database as well as `show ip route`.
