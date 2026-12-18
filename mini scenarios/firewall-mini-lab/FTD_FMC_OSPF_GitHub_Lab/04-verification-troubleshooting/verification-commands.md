# 04 — Verification and Troubleshooting

## 1. Before redistribution: verify adjacencies

### On R6

```cisco
show ip ospf neighbor
show ip ospf interface brief
show ip route 198.51.100.1
show ip route 172.16.12.0
show ip protocols
```

Expected:
- R9 neighbor is FULL on the R6–R9 transit link.
- R6 has an OSPF route to R9 Loopback0 through `172.16.12.2`.

After FTD OSPF is enabled, R6 should also show FTD as an OSPF neighbor on the `192.168.1.0/24` link.

### On R9

```cisco
show ip ospf neighbor
show ip route 192.168.1.0
show ip route 198.51.100.1
show ip protocols
```

Expected:
- R6 neighbor is FULL on the R6–R9 transit link.
- R9 owns Loopback0 `198.51.100.1/32`.
- After FTD joins OSPF, R9 should learn `192.168.1.0/24` through R6.

## 2. On FTD Diagnostic CLI

If at the regular FTD prompt `>`:

```text
system support diagnostic-cli
```

At the Diagnostic CLI prompt, enter:

```text
enable
```

If prompted for an enable password, use the locally configured enable password. In this lab the user previously reached `firepower#` by pressing Enter at the password prompt.

Verification commands:

```text
show ospf neighbor
show ospf
show route 198.51.100.1
show route ospf
show ospf database external
show ospf interface
```

Expected:
- R6 is a neighbor on the FTD outside interface.
- `198.51.100.1/32` appears as an OSPF-learned route. Verify route code and next hop, expected via `192.168.1.1`.

## 3. After connected redistribution

### On R6

```cisco
show ip route 10.10.10.0
show ip route 10.20.20.0
show ip route 10.30.30.0
show ip ospf database external
```

Expected for routes installed from FTD: OSPF external routes, normally `O E2`, next hop `192.168.1.2`.

Caution: the previously reported static route to Corporate `10.10.10.0/24` can remain in R6's RIB instead of the OSPF route because static administrative distance is normally lower. Check the external LSA database as well.

### On R9

```cisco
show ip route 10.10.10.0
show ip route 10.20.20.0
show ip route 10.30.30.0
show ip ospf database external
```

Expected: all three prefixes learned as OSPF external routes through R6, next hop `172.16.12.1`.

## 4. Traffic tests after routing is verified

Only after R6 and R9 have the return routes, disable the three Dynamic PAT rules in FMC for a routing-only test. Keep ACP rules allowing the intended traffic.

From the Corporate PC, use the real host address in the VLAN:

```text
ping 198.51.100.1
```

Repeat from a Guest host and Server host only if they exist, are correctly addressed, and their ACP permits the test.

With NAT disabled, R9 should see the original sources (for example 10.10.10.x, 10.20.20.x, 10.30.30.x), not 192.168.1.2.

## 5. Troubleshooting matrix

| Symptom | Check |
|---|---|
| R6–R9 adjacency not FULL | Interface up/up; 172.16.12.0/30 mask; Area 0; hello/dead timers; authentication; MTU |
| FTD does not see R6 | FTD G0/1 and R6 E0/0 addressing; OSPF area; network object `192.168.1.0/24`; deployment; OSPF interface status |
| FTD sees R6 but no R9 loopback route | R6/R9 OSPF neighbor and R9 loopback network statement; check R6 OSPF route to 198.51.100.1 |
| R6 does not show all VLAN routes | FTD ASBR role; Connected redistribution; Subnets enabled; route-map match; prefix-list entries; deployment |
| R6 does not show Corporate O E2 | Static route may be preferred in RIB; inspect `show ip ospf database external`; check exact prefix and route-map |
| R9 does not learn VLAN routes | Check R6 received external LSAs; R6–R9 FULL adjacency; OSPF database on R9 |
| Ping fails after NAT disabled | Check return routes on R6/R9, ACP rule, host default gateway, host firewall, and route selection |

## 6. Do not confuse routing and access control

- OSPF forms adjacencies and exchanges routes.
- The route map filters which connected prefixes FTD redistributes.
- ACP permits or blocks user traffic.
- NAT changes packet addresses; it does not create routing information.
- The Management0/0 route is separate from the data-plane OSPF routing table.
