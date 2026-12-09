# Route Propagation Map

## 1. The two redistribution boundaries

| Boundary | IGP side | BGP side | Routes moving into BGP | Routes moving into the IGP |
|---|---|---|---|---|
| R2 | OSPF process 10 | BGP AS 65001 | OSPF campus prefix `192.168.10.0/24` | Eligible BGP routes, including the branch and external prefixes |
| R3 | EIGRP AS 100 | BGP AS 65001 | EIGRP branch prefix `192.168.40.0/24` | Eligible BGP routes, including the campus and external prefixes |

## 2. Example route journey: OSPF campus to external AS 65020

1. R5 advertises `192.168.10.0/24` into OSPF Area 10.
2. R1, the ABR, advertises the area route into Area 0.
3. R2 learns the route through OSPF.
4. R2 redistributes the eligible OSPF route into BGP AS 65001.
5. R3 learns it from R2 through iBGP.
6. R3 advertises the route to R8 through eBGP; R8 sees AS 65001 in the AS_PATH.

## 3. Example route journey: EIGRP branch to external AS 65010

1. R4 advertises `192.168.40.0/24` through EIGRP AS 100.
2. R3 learns it from R4.
3. R3 redistributes the eligible EIGRP route into BGP AS 65001.
4. R2 learns it from R3 through iBGP.
5. R2 advertises the route to R7 through eBGP; R7 sees AS 65001 in the AS_PATH.

## 4. Example external route journey

- R7 originates `203.0.113.0/24` in AS 65010. It reaches R2 through eBGP, R3 through iBGP and R8 through eBGP.
- R8 originates `198.51.100.0/24` in AS 65020. It reaches R3 through eBGP, R2 through iBGP and R7 through eBGP.

## 5. Why tags and filters are included

A simple two-way redistribution configuration can allow a route to return to the protocol from which it originally came. The configuration files therefore use:

- A prefix-list exclusion for the local IGP LAN at each boundary, so that the boundary does not re-inject its own IGP LAN back into that IGP through BGP.
- A route tag (`65001`) on BGP routes injected into OSPF/EIGRP.
- A route-map deny for that tag when IGP routes are redistributed back into BGP.

These controls are an instructional starting policy, not a universal production policy. A production deployment should use a documented prefix allow-list, explicit route tags/communities, route-map sequence review and a route-leak test plan.
