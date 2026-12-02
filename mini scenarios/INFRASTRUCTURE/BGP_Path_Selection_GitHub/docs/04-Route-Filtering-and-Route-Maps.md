# 04 — Route filtering and route-maps

## Inbound versus outbound

The direction is always described from the local router's point of view:

- **Inbound (`in`)**: apply the policy to routes received from the neighbor before those routes are used in local BGP best-path selection.
- **Outbound (`out`)**: apply the policy to routes the local router is preparing to advertise to that neighbor.

| Configuration example | Meaning |
|---|---|
| `neighbor 10.0.13.2 prefix-list ISP1-IN in` | R1 filters routes received from R3 |
| `neighbor 10.0.13.2 prefix-list CUSTOMER-OUT out` | R1 filters routes sent from R1 to R3 |
| `neighbor 10.0.14.2 route-map ISP2-POLICY in` | R1 changes attributes on routes received from R4 |
| `neighbor 10.0.13.1 route-map ISP1-PREPEND out` under R3 | R3 changes attributes on routes advertised from R3 to R1 |

## Prefix-list logic

Exact prefix:

```cisco
ip prefix-list PL-EXACT permit 203.0.113.0/24
```

The line matches exactly `203.0.113.0/24`.

The prefix and more-specific subnets:

```cisco
ip prefix-list PL-MORE permit 203.0.113.0/24 le 32
```

A range of prefix lengths:

```cisco
ip prefix-list PL-RANGE permit 203.0.113.0/24 ge 25 le 28
```

- `ge` means greater than or equal to the specified prefix length.
- `le` means less than or equal to the specified prefix length.

A prefix-list has an implicit deny at the end. Anything that does not match a permit entry is denied when the list is used as a filter.

## Route-map logic

A route-map sequence can match a prefix-list and then set or permit attributes. Example:

```cisco
ip prefix-list DEST permit 203.0.113.0/24
!
route-map SET-LP permit 10
 match ip address prefix-list DEST
 set local-preference 200
route-map SET-LP permit 100
```

- Sequence 10 matches the main lab prefix and sets Local Preference to 200.
- Sequence 100 has no match condition, so it permits other prefixes without changing them.
- If sequence 100 is omitted, a route that does not match sequence 10 reaches the route-map's implicit deny and can be filtered unintentionally.

## `soft-reconfiguration inbound` and Route Refresh

The base R1 configuration includes `soft-reconfiguration inbound` for R3 and R4. This stores a pre-policy copy of routes received from those neighbors and makes the `received-routes` view available on supported IOS versions, at the cost of additional memory.

Modern BGP implementations commonly support Route Refresh, which allows a router to request that its neighbor resend routes after an inbound policy change without keeping a separate pre-policy copy. The supported behaviour depends on the IOS image and negotiated capabilities.

## Soft reset direction

A soft reset is run on the router where you want to refresh its policy:

```cisco
clear ip bgp 10.0.13.2 soft in
```

Run on R1: reprocess routes received from R3 using R1's inbound policy.

```cisco
clear ip bgp 10.0.13.1 soft out
```

Run on R3: resend R3's advertised routes to R1 using R3's outbound policy.

The neighbor IP in the command is the remote peer as seen from the router where the command is entered. Do not confuse `soft in` and `soft out`.
