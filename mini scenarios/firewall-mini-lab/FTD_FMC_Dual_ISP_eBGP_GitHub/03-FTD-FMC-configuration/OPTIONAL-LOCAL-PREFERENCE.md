# Optional Advanced Exercise — Prefer ISP1 or ISP2 with Local Preference

## Objective

Control which upstream path FTD prefers for a prefix received from R6 and R10. This is a BGP policy decision, not an OSPF metric change.

## Concept

Local Preference is evaluated within the local BGP AS. A higher Local Preference is preferred. The common default is 100.

Example policy:

| Neighbor | Inbound Local Preference | Result |
|---|---:|---|
| R6 / 192.168.1.1 | 200 | Prefer ISP1 |
| R10 / 192.168.2.1 | 100 | ISP2 remains an alternative |

To prefer ISP2 instead, reverse the values.

## FMC workflow (perform only after baseline BGP is stable)

1. Create a Route Map object for ISP1, for example `RM-BGP-IN-ISP1-PREFER`.
2. Add a permit entry (sequence 10).
3. In the BGP Set Clause, set Local Preference to 200.
4. Create `RM-BGP-IN-ISP2-BACKUP`, permit sequence 10, set Local Preference to 100.
5. In **Devices > Device Management > Edit FTD > Routing > Global > BGP > IPv4 > Neighbor**, edit the R6 neighbor and select the ISP1 route map as its **Incoming Route Map**.
6. Edit the R10 neighbor and select the ISP2 route map as its **Incoming Route Map**.
7. Save and deploy.
8. Verify the BGP table for `198.51.100.1/32` and the selected next hop.

Exact route-map object controls can vary by FMC patch/build. Confirm that the Route Map Set Clause explicitly shows Local Preference before attaching it to a neighbor. If the set clause is not available in your UI, stop and capture the screen rather than substituting a CLI command that FMC may overwrite.

## Verification

On FTD:

```text
show bgp 198.51.100.1
show route 198.51.100.1
```

The path learned from ISP1 should show Local Preference 200 and become the best path, assuming the route remains valid and no higher-precedence attribute is configured.

## Safety note

Do not change Local Preference on the routers for this specific exercise; apply the inbound policies on FTD so the selection decision is easy to understand in one place.
