# FMC – configure and verify the ECMP Traffic Zone

## Objective

Allow FTD Global virtual router to use two equal-cost OSPF paths to the same prefix across two different routed egress interfaces:

- `NEW-ISP1-TO-FTD` through `192.168.1.1`.
- `NEW-ISP2-TO-FTD` through `192.168.2.1`.

## Important concepts

- An **ECMP Traffic Zone** is a routing object used to group interfaces for equal-cost routing.
- It is not a Security Zone.
- In this lab the two security zones remain `OUTSIDE-ZONE-FTD1` and `OUTSIDE2-ZONE` unless a deliberate policy redesign is made.
- An interface can belong to only one ECMP Traffic Zone.
- The two interfaces must be in the same virtual router (here, Global), be routed interfaces, and have logical names.
- Cisco FMC 7.3 documents a maximum of eight interfaces per ECMP zone.

## A. Inspect the existing zone first

Navigate to:

**Devices > Device Management > edit FTD > Routing > Global > ECMP**

Look for the existing zone:

`ECMP-WAN-PATHS`

The lab operator previously confirmed that this zone exists and contains:

- `NEW-ISP1-TO-FTD`
- `NEW-ISP2-TO-FTD`

If both interfaces are already displayed, do not click Add and attempt to add them again. FMC correctly reports an invalid interface usage error if an interface is assigned to another ECMP zone or is re-added to an existing one.

## B. If the ECMP zone does not exist

Only if it is genuinely absent:

1. Confirm the selected virtual router is `Global`.
2. Click **ECMP > Add**.
3. Name the zone `ECMP-WAN-PATHS`.
4. Select `NEW-ISP1-TO-FTD` and `NEW-ISP2-TO-FTD` from Available Interfaces.
5. Click Add, then OK.
6. Save and deploy.

If FMC says an interface is already used by `ECMP-WAN-PATHS`, cancel the duplicate add operation and inspect/edit the existing zone. Do not create a second zone.

## C. Policy consistency review

Before using real client traffic across both links, inspect the ACP rules and NAT rules that reference the two outside zones. Ensure the intended traffic is handled consistently when either egress path is selected. Cisco's FMC 7.3 PBR/ECMP guidance says ECMP interfaces should apply the same access-policy rules. Do not blindly merge Security Zones or rename working interfaces; review the actual policy dependencies first.

## D. Save, deploy and verify

1. Save the Routing configuration.
2. Deploy to the managed device `FTD`.
3. At `firepower#`, run:

```text
show ospf neighbor
show ospf interface NEW-ISP1-TO-FTD
show ospf interface NEW-ISP2-TO-FTD
show route 198.51.100.1
```

## Expected equal-cost route

Both FTD interface costs were reported as 10. FTD's current route via R6 was reported as metric 21. R10 reported an OSPF metric of 11 toward the R9 loopback. Therefore the expected path through R10 is also 21, provided that the R10 path's metric is being measured to the same prefix and the downstream cost has not changed.

After ECMP is active, expect two route descriptors for `198.51.100.1/32`:

| Next hop | Egress interface | Expected metric |
|---|---|---:|
| `192.168.1.1` | `NEW-ISP1-TO-FTD` | 21 |
| `192.168.2.1` | `NEW-ISP2-TO-FTD` | 21 |

Where reported, the traffic-share count should be 2. If only one path is installed, do not assume that the ECMP zone alone guarantees the desired route; re-check the full route metric, neighbors, interface membership and deployment status.

## Flow hashing

ECMP does not generally alternate every packet of one flow between two gateways. FTD uses a hash-based method to select a path for a flow. A single ping may therefore remain on one path. To observe distribution, use multiple independent source/destination/protocol/port combinations and examine captures/counters on both egress paths.

## Failure and recovery

Use the controlled procedure in `04-verification-and-failover/FAILOVER-TESTS.md`. Do not shut down an interface that is used for FMC management or another unrelated purpose. Only simulate failure on the lab's FTD–R6 or FTD–R10 data link, and restore it immediately after recording the result.
