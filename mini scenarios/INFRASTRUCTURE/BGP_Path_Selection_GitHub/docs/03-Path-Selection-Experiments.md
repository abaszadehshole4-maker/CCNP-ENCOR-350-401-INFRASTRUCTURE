# 03 — BGP path-selection experiments

## Rules for running the experiments

- Begin from a verified baseline.
- Run **one experiment at a time**.
- Remove the previous experiment's policy before beginning the next one.
- A route-map with no matching later `permit` sequence has an implicit deny at the end. In the examples below, sequence `100 permit` lets unrelated prefixes pass unchanged.
- Run the soft refresh on the router and in the direction where the policy is applied.
- After every change, inspect both `show ip bgp 203.0.113.0` and `show ip route 203.0.113.0` on R1.

## Experiment 1 — Weight: prefer ISP1 on R1

**Objective:** Make R1 prefer the route received directly from ISP1 (R3), regardless of the other route attributes, by assigning that path a higher Cisco Weight.

**Apply on R1:**

```cisco
ip prefix-list DEST seq 5 permit 203.0.113.0/24
!
route-map ISP1-WEIGHT permit 10
 match ip address prefix-list DEST
 set weight 500
route-map ISP1-WEIGHT permit 100
!
router bgp 65001
 neighbor 10.0.13.2 route-map ISP1-WEIGHT in
end
```

**Refresh on R1** (policy is inbound on R1):

```cisco
clear ip bgp 10.0.13.2 soft in
```

**Verify on R1:**

```cisco
show ip bgp 203.0.113.0
show ip route 203.0.113.0
```

**Expected:** The R3 path has Weight `500` and should be selected, provided the route is valid and present. Weight is local to R1; it is not advertised to R2 or other BGP peers.

**Remove before the next experiment:**

```cisco
router bgp 65001
 no neighbor 10.0.13.2 route-map ISP1-WEIGHT in
end
clear ip bgp 10.0.13.2 soft in
```

## Experiment 2 — Local Preference: prefer ISP2 within AS 65001

**Objective:** Make the ISP2 path more attractive within customer AS 65001. Local Preference is shared with iBGP peers in the AS.

**Apply on R1:**

```cisco
ip prefix-list DEST seq 5 permit 203.0.113.0/24
!
route-map ISP2-LOCALPREF permit 10
 match ip address prefix-list DEST
 set local-preference 200
route-map ISP2-LOCALPREF permit 100
!
router bgp 65001
 neighbor 10.0.14.2 route-map ISP2-LOCALPREF in
end
```

**Refresh on R1:**

```cisco
clear ip bgp 10.0.14.2 soft in
```

**Verify on R1:**

```cisco
show ip bgp 203.0.113.0
show ip route 203.0.113.0
```

**Expected:** The R4 path has Local Preference `200`, which is greater than the default `100`, and becomes best if the earlier attributes are equal.

**Remove:**

```cisco
router bgp 65001
 no neighbor 10.0.14.2 route-map ISP2-LOCALPREF in
end
clear ip bgp 10.0.14.2 soft in
```

## Experiment 3 — AS_PATH prepending: make ISP1 less preferred

**Objective:** Demonstrate that a longer AS_PATH is less preferred when higher-priority attributes are equal.

**Apply on R3:**

```cisco
ip prefix-list DEST seq 5 permit 203.0.113.0/24
!
route-map ISP1-PREPEND permit 10
 match ip address prefix-list DEST
 set as-path prepend 65010 65010 65010
route-map ISP1-PREPEND permit 100
!
router bgp 65010
 neighbor 10.0.13.1 route-map ISP1-PREPEND out
end
```

**Refresh on R3** because the outbound policy is configured on R3:

```cisco
clear ip bgp 10.0.13.1 soft out
```

**Verify on R1:**

```cisco
show ip bgp 203.0.113.0
```

**Expected:** R1 sees additional `65010` entries in the ISP1 AS_PATH. The ISP1 path should lose to an otherwise equivalent shorter path.

**Important direction rule:** Do not issue `clear ip bgp 10.0.13.2 soft out` on R1 to refresh R3's outbound route-map. That would refresh R1's advertisements toward R3, not R3's advertisements toward R1.

**Remove on R3:**

```cisco
router bgp 65010
 no neighbor 10.0.13.1 route-map ISP1-PREPEND out
end
clear ip bgp 10.0.13.1 soft out
```

## Experiment 4 — ORIGIN: compare IGP, EGP, and Incomplete

**Objective:** Demonstrate the ORIGIN preference when preceding path attributes are equal: IGP (`i`) is preferred over EGP (`e`), which is preferred over Incomplete (`?`).

Create the prefix list on both R4 and R5:

```cisco
ip prefix-list DEST seq 5 permit 203.0.113.0/24
```

**Apply on R4 (ISP2):**

```cisco
route-map SET-EGP permit 10
 match ip address prefix-list DEST
 set origin egp 65020
route-map SET-EGP permit 100
!
router bgp 65020
 neighbor 10.0.14.1 route-map SET-EGP out
end
```

**Apply on R5 (ISP3):**

```cisco
route-map SET-INCOMPLETE permit 10
 match ip address prefix-list DEST
 set origin incomplete
route-map SET-INCOMPLETE permit 100
!
router bgp 65030
 neighbor 10.0.25.1 route-map SET-INCOMPLETE out
end
```

**Refresh on the routers where the outbound policies are configured:**

```cisco
! On R4
clear ip bgp 10.0.14.1 soft out
!
! On R5
clear ip bgp 10.0.25.1 soft out
```

**Verify on R1:**

```cisco
show ip bgp 203.0.113.0
```

**Expected:** ISP1's IGP-origin path (`i`) is preferred when the higher-priority attributes are equal. The ISP2 route should show `e`, and the ISP3 route via R2 should show `?`.

**Remove on R4 and R5 and refresh outbound:**

```cisco
! On R4
router bgp 65020
 no neighbor 10.0.14.1 route-map SET-EGP out
end
clear ip bgp 10.0.14.1 soft out
!
! On R5
router bgp 65030
 no neighbor 10.0.25.1 route-map SET-INCOMPLETE out
end
clear ip bgp 10.0.25.1 soft out
```

## Experiment 5 — MED: lowest value wins

**Objective:** Set different MED values on the three provider paths and observe that the lowest MED wins when the preceding attributes are equal.

By default, BGP generally compares MED between paths learned from the same neighboring AS. This lab intentionally enables `bgp always-compare-med` so R1 compares the MED values from the three different provider ASes.

Create the same prefix list on R3, R4, and R5:

```cisco
ip prefix-list DEST seq 5 permit 203.0.113.0/24
```

**Apply on R3 (ISP1):**

```cisco
route-map ISP1-MED permit 10
 match ip address prefix-list DEST
 set metric 50
route-map ISP1-MED permit 100
!
router bgp 65010
 neighbor 10.0.13.1 route-map ISP1-MED out
end
```

**Apply on R4 (ISP2):**

```cisco
route-map ISP2-MED permit 10
 match ip address prefix-list DEST
 set metric 100
route-map ISP2-MED permit 100
!
router bgp 65020
 neighbor 10.0.14.1 route-map ISP2-MED out
end
```

**Apply on R5 (ISP3):**

```cisco
route-map ISP3-MED permit 10
 match ip address prefix-list DEST
 set metric 200
route-map ISP3-MED permit 100
!
router bgp 65030
 neighbor 10.0.25.1 route-map ISP3-MED out
end
```

The ISP3 value is deliberately set to `200`. Without this, an unset/default MED could be treated as `0` and unexpectedly win when `always-compare-med` is enabled.

**Enable MED comparison on R1:**

```cisco
router bgp 65001
 bgp always-compare-med
end
```

**Refresh outbound on each provider router:**

```cisco
! On R3
clear ip bgp 10.0.13.1 soft out
!
! On R4
clear ip bgp 10.0.14.1 soft out
!
! On R5
clear ip bgp 10.0.25.1 soft out
```

**Verify on R1:**

```cisco
show ip bgp 203.0.113.0
```

**Expected MED values at R1:** ISP1 = `50`, ISP2 = `100`, ISP3 via R2 = `200`. With preceding attributes equal, the ISP1 route should win because `50` is the lowest MED.

**Remove the experiment:**

On R1:

```cisco
router bgp 65001
 no bgp always-compare-med
end
```

On R3:

```cisco
router bgp 65010
 no neighbor 10.0.13.1 route-map ISP1-MED out
end
clear ip bgp 10.0.13.1 soft out
```

On R4:

```cisco
router bgp 65020
 no neighbor 10.0.14.1 route-map ISP2-MED out
end
clear ip bgp 10.0.14.1 soft out
```

On R5:

```cisco
router bgp 65030
 no neighbor 10.0.25.1 route-map ISP3-MED out
end
clear ip bgp 10.0.25.1 soft out
```

## Experiment 6 — Inbound prefix filtering on R1

**Objective:** Accept only `203.0.113.0/24` from ISP1. Reject the secondary prefix `198.51.100.0/24` when it is received from R3.

**Apply on R1:**

```cisco
ip prefix-list ISP1-IN seq 5 permit 203.0.113.0/24
!
router bgp 65001
 neighbor 10.0.13.2 prefix-list ISP1-IN in
end
```

**Refresh on R1:**

```cisco
clear ip bgp 10.0.13.2 soft in
```

**Verify on R1:**

```cisco
show ip bgp neighbors 10.0.13.2 routes
show ip bgp neighbors 10.0.13.2 received-routes
show ip bgp 198.51.100.0
```

**Expected:** The ISP1 accepted-routes view contains `203.0.113.0/24` but not `198.51.100.0/24`. The `received-routes` view can show the pre-policy routes because the base R1 configuration enables `soft-reconfiguration inbound` for R3. The second prefix may still exist in R1's overall BGP table because it can be learned from ISP2 or ISP3; this experiment filters only the route received from ISP1.

**Remove:**

```cisco
router bgp 65001
 no neighbor 10.0.13.2 prefix-list ISP1-IN in
end
clear ip bgp 10.0.13.2 soft in
```

## Experiment 7 — Outbound prefix filtering

**Objective:** Control which customer-originated prefix R1 advertises to ISP1.

The base topology does not include a customer-originated prefix on R1, so add a test loopback for this experiment only.

**On R1:**

```cisco
interface Loopback100
 description Customer test prefix for outbound filtering
 ip address 192.0.2.1 255.255.255.0
!
router bgp 65001
 network 192.0.2.0 mask 255.255.255.0
end
```

Create an outbound prefix list and apply it toward R3:

```cisco
ip prefix-list CUSTOMER-OUT seq 5 permit 192.0.2.0/24
!
router bgp 65001
 neighbor 10.0.13.2 prefix-list CUSTOMER-OUT out
end
```

**Refresh on R1:**

```cisco
clear ip bgp 10.0.13.2 soft out
```

**Verify on R1:**

```cisco
show ip bgp neighbors 10.0.13.2 advertised-routes
```

**Expected:** R1 advertises `192.0.2.0/24` to ISP1. Other prefixes are not advertised to that neighbor by this prefix-list.

**Remove:**

```cisco
router bgp 65001
 no neighbor 10.0.13.2 prefix-list CUSTOMER-OUT out
 no network 192.0.2.0 mask 255.255.255.0
end
no interface Loopback100
clear ip bgp 10.0.13.2 soft out
```

## Experiment 8 — Combine a prefix-list and route-map

**Objective:** Match one destination prefix and set Local Preference, while passing unrelated prefixes unchanged.

**On R1:**

```cisco
ip prefix-list DEST seq 5 permit 203.0.113.0/24
!
route-map ISP2-POLICY permit 10
 match ip address prefix-list DEST
 set local-preference 250
route-map ISP2-POLICY permit 100
!
router bgp 65001
 neighbor 10.0.14.2 route-map ISP2-POLICY in
end
```

Refresh and verify:

```cisco
clear ip bgp 10.0.14.2 soft in
show ip bgp 203.0.113.0
show ip route 203.0.113.0
```

**Expected:** The ISP2 route receives Local Preference `250` and becomes best if earlier attributes are equal. The final route-map permit sequence allows non-matching routes to pass without changing their attributes.

**Remove:**

```cisco
router bgp 65001
 no neighbor 10.0.14.2 route-map ISP2-POLICY in
end
clear ip bgp 10.0.14.2 soft in
```

## Experiment recording table

For each experiment, save the before-and-after output from `show ip bgp 203.0.113.0` and `show ip route 203.0.113.0`.

| Experiment | Attribute/policy changed | Expected selected path | Evidence saved? |
|---|---|---|---|
| Baseline | None | Determined by baseline attributes and tie-breaks | ☐ |
| 1 | Weight 500 on R3 path at R1 | ISP1 / R3 | ☐ |
| 2 | Local Preference 200 on R4 path | ISP2 / R4 | ☐ |
| 3 | Prepend AS 65010 on R3 outbound | Shorter alternative path | ☐ |
| 4 | ORIGIN i / e / ? | ISP1 / IGP origin | ☐ |
| 5 | MED 50 / 100 / 200 | ISP1 / R3 | ☐ |
| 6 | Inbound prefix-list from ISP1 | ISP1 route to 203/24 accepted; 198/24 rejected from ISP1 | ☐ |
| 7 | Outbound prefix-list to ISP1 | Only 192.0.2.0/24 advertised | ☐ |
| 8 | Route-map + prefix-list | ISP2 route gets Local Preference 250 | ☐ |
