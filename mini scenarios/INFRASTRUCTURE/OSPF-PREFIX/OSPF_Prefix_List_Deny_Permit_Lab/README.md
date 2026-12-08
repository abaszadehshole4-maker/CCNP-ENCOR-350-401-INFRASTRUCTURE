# OSPF Prefix-List DENY / PERMIT Lab
**Cisco IOS / IOSv / CSR-style CLI | Beginner to advanced walkthrough**

## 1. Lab goal

Build a three-router OSPF area 0 network. Then use an OSPF `distribute-list prefix` on **R3** to stop one OSPF-learned route from being installed in R3's routing table while allowing the other OSPF routes.

This lab teaches an important distinction:

- A prefix-list is an ordered set of permit/deny rules.
- `distribute-list prefix ... in` filters OSPF routes from the local routing table on the router where it is applied.
- It does **not** remove the LSA from the OSPF link-state database and does not stop the LSA being flooded to other OSPF routers.
- OSPF is a link-state protocol. Do not treat this command as if it were a distance-vector outbound route filter.

## 2. Topology

```text
        Loopback0                         Loopback0
      10.10.10.1/24                     10.20.20.1/24
           |                                  |
        +------+       192.0.2.0/30         +------+
        |  R1  |----------------------------|  R2  |
        |      | .1                      .2 |      |
        +------+                            +------+
                                                |
                                      198.51.100.0/30
                                           .1 | .2
                                           +------+
                                           |  R3  |
                                           +------+
                                                |
                                          Loopback0
                                        10.30.30.1/24
```

Logical interface/IP plan:

| Router | Interface | Address | Purpose |
|---|---|---|---|
| R1 | G0/0 | 192.0.2.1/30 | R1-R2 link |
| R2 | G0/0 | 192.0.2.2/30 | R1-R2 link |
| R2 | G0/1 | 198.51.100.1/30 | R2-R3 link |
| R3 | G0/0 | 198.51.100.2/30 | R2-R3 link |
| R1 | Lo0 | 10.10.10.1/24 | R1 LAN/test prefix (blocked at R3) |
| R2 | Lo0 | 10.20.20.1/24 | R2 LAN/test prefix (permitted at R3) |
| R3 | Lo0 | 10.30.30.1/24 | R3 local LAN |

> Interface names vary by image. If your router uses `Ethernet0/0`, `GigabitEthernet0/0/0`, etc., substitute the correct interface name consistently. This package uses `GigabitEthernet0/0` and `GigabitEthernet0/1`.

## 3. What we expect

Before filtering, R3 should learn both:
- `10.10.10.0/24` from R1 through R2
- `10.20.20.0/24` from R2

After applying the prefix-list on R3:
- `10.10.10.0/24` should no longer appear as an OSPF route in R3's routing table.
- `10.20.20.0/24` should remain in R3's routing table.
- The R1 LSA may still be visible in `show ip ospf database`.

The filter is local to R3. R1 and R2 continue to have their normal OSPF routes.

## 4. Prefix-list logic

The prefix-list is evaluated from the lowest sequence number to the highest. The first matching entry decides the result.

```cisco
ip prefix-list R3-OSPF-IN seq 5 deny 10.10.10.0/24
ip prefix-list R3-OSPF-IN seq 10 permit 0.0.0.0/0 le 32
```

Meaning:
- Sequence 5: deny exactly `10.10.10.0/24`.
- Sequence 10: permit all IPv4 prefixes of any mask length from /0 through /32, except the prefix already denied by sequence 5.
- There is also an implicit deny at the end of every prefix-list. The explicit permit-all line is therefore important in this example.

`0.0.0.0/0 le 32` matches all IPv4 prefixes. It is not the same as `0.0.0.0/0` without `le 32`, which matches only the default route.

## 5. Stage 0 — Prepare your lab

1. Add three Cisco routers to EVE-NG/GNS3.
2. Connect R1 G0/0 to R2 G0/0.
3. Connect R2 G0/1 to R3 G0/0.
4. Start all routers and open their consoles.
5. Check interface names with:

```cisco
show ip interface brief
```

6. If interfaces are administratively down, enable them with `no shutdown`.

No switch is required for this routed point-to-point lab.

## 6. Stage 1 — Configure R1

Enter these commands on R1:

```cisco
enable
configure terminal
hostname R1
no ip domain-lookup

interface GigabitEthernet0/0
 description LINK-TO-R2
 ip address 192.0.2.1 255.255.255.252
 no shutdown
 exit

interface Loopback0
 description R1-TEST-LAN-WILL-BE-DENIED-AT-R3
 ip address 10.10.10.1 255.255.255.0
 exit

router ospf 10
 router-id 1.1.1.1
 network 192.0.2.0 0.0.0.3 area 0
 network 10.10.10.0 0.0.0.255 area 0
 passive-interface Loopback0
 exit

end
write memory
```

Explanation:
- `router ospf 10` starts OSPF process 10. The process number is locally significant; it does not need to match on other routers.
- `router-id` gives the router a stable OSPF identity.
- `network` statements select interfaces and place them in area 0.
- `passive-interface Loopback0` advertises the loopback network but prevents OSPF hello packets from being sent out that interface.

## 7. Stage 2 — Configure R2

```cisco
enable
configure terminal
hostname R2
no ip domain-lookup

interface GigabitEthernet0/0
 description LINK-TO-R1
 ip address 192.0.2.2 255.255.255.252
 no shutdown
 exit

interface GigabitEthernet0/1
 description LINK-TO-R3
 ip address 198.51.100.1 255.255.255.252
 no shutdown
 exit

interface Loopback0
 description R2-TEST-LAN-WILL-BE-PERMITTED-AT-R3
 ip address 10.20.20.1 255.255.255.0
 exit

router ospf 10
 router-id 2.2.2.2
 network 192.0.2.0 0.0.0.3 area 0
 network 198.51.100.0 0.0.0.3 area 0
 network 10.20.20.0 0.0.0.255 area 0
 passive-interface Loopback0
 exit

end
write memory
```

## 8. Stage 3 — Configure R3 (before filtering)

```cisco
enable
configure terminal
hostname R3
no ip domain-lookup

interface GigabitEthernet0/0
 description LINK-TO-R2
 ip address 198.51.100.2 255.255.255.252
 no shutdown
 exit

interface Loopback0
 description R3-LOCAL-LAN
 ip address 10.30.30.1 255.255.255.0
 exit

router ospf 10
 router-id 3.3.3.3
 network 198.51.100.0 0.0.0.3 area 0
 network 10.30.30.0 0.0.0.255 area 0
 passive-interface Loopback0
 exit

end
write memory
```

## 9. Stage 4 — Verify the base OSPF adjacency

Run on all routers:

```cisco
show ip interface brief
show ip ospf neighbor
show ip route ospf
show ip protocols
```

Expected neighbors:
- R1 sees R2.
- R2 sees R1 and R3.
- R3 sees R2.

Expected route observations:
- R3 should initially have OSPF routes for `10.10.10.0/24` and `10.20.20.0/24`.
- R3 should have a connected route for its own `10.30.30.0/24`.
- The exact OSPF metric and next-hop display depend on the image and interface costs.

If an adjacency does not form, check:
- Both ends of each link are in the same subnet.
- Interfaces are up/up.
- Both ends use area 0 on the link.
- No duplicate router IDs.
- OSPF is enabled on the intended interfaces.

## 10. Stage 5 — Record the baseline on R3

Before applying the filter, run:

```cisco
R3# show ip route 10.10.10.0
R3# show ip route 10.20.20.0
R3# show ip ospf database
```

Both remote loopback networks should be in the routing table. Save the output or take screenshots for your lab evidence.

## 11. Stage 6 — Create the DENY / PERMIT prefix-list on R3

Only on R3:

```cisco
configure terminal
ip prefix-list R3-OSPF-IN seq 5 deny 10.10.10.0/24
ip prefix-list R3-OSPF-IN seq 10 permit 0.0.0.0/0 le 32
end
```

Inspect it:

```cisco
show ip prefix-list
show ip prefix-list R3-OSPF-IN
```

At this point the prefix-list exists, but it is not yet filtering OSPF until it is applied.

## 12. Stage 7 — Apply the prefix-list to OSPF on R3

```cisco
configure terminal
router ospf 10
 distribute-list prefix R3-OSPF-IN in
end
```

This applies the filter to OSPF routes considered for installation in R3's local IPv4 routing table.

> Important: Do not add `out` here. This lab is demonstrating inbound local route filtering on R3. OSPF does not generally support distance-vector-style outbound filtering of its LSAs with this command.

## 13. Stage 8 — Verify the result

On R3:

```cisco
show ip prefix-list R3-OSPF-IN
show ip route ospf
show ip route 10.10.10.0
show ip route 10.20.20.0
show ip ospf database
show ip ospf neighbor
```

Expected:
- `10.10.10.0/24` is absent from R3's routing table as an OSPF route.
- `10.20.20.0/24` remains as an OSPF route.
- R3's OSPF neighbor relationship with R2 remains FULL.
- The Router-LSA information for R1 can still be present in the OSPF database.

The LSDB check is the key learning point: route filtering here does not erase the topology information from the OSPF database.

## 14. Stage 9 — Test reachability carefully

From R3:

```cisco
ping 10.20.20.1
ping 10.10.10.1
```

The ping to `10.20.20.1` should normally succeed because R3 retains the route to that prefix.

The ping to `10.10.10.1` should normally fail because R3 no longer has a route to that destination. A failed ping is not the only proof; use `show ip route` as the authoritative routing-table check.

From R1 or R2, verify their own routing tables have not been filtered by the R3-only configuration.

## 15. Stage 10 — Modify the policy

### Exercise A: Deny R2's loopback instead

On R3, replace the list:

```cisco
configure terminal
no ip prefix-list R3-OSPF-IN
ip prefix-list R3-OSPF-IN seq 5 deny 10.20.20.0/24
ip prefix-list R3-OSPF-IN seq 10 permit 0.0.0.0/0 le 32
end
```

Check which remote loopback is now present/absent.

### Exercise B: Permit only R2's /24 and deny everything else

Use this alternative list on R3:

```cisco
configure terminal
no ip prefix-list R3-OSPF-IN
ip prefix-list R3-OSPF-IN seq 5 permit 10.20.20.0/24
end
```

Because of the implicit deny, only the exact `10.20.20.0/24` prefix is permitted by this list. Other OSPF routes are filtered from R3's routing table.

### Exercise C: Permit a range of more-specific prefixes

Example syntax:

```cisco
ip prefix-list EXAMPLE seq 5 permit 10.20.0.0/16 le 24
```

This matches prefixes contained within `10.20.0.0/16` whose prefix lengths are /16 through /24. It does not match unrelated networks.

## 16. Stage 11 — Remove the filter / restore the lab

On R3:

```cisco
configure terminal
router ospf 10
 no distribute-list prefix R3-OSPF-IN in
 exit
no ip prefix-list R3-OSPF-IN
end
```

Then verify:

```cisco
show ip route 10.10.10.0
show ip route 10.20.20.0
show ip ospf neighbor
```

Both remote loopbacks should be eligible to return to R3's routing table. Allow a short time for OSPF processing, then check again.

## 17. Troubleshooting guide

| Symptom | Checks |
|---|---|
| No OSPF neighbor | `show ip ospf neighbor`, `show ip interface brief`, area, subnet, hello/dead timers, network type |
| R3 has neither remote loopback | Check OSPF adjacency first; inspect `show ip protocols` and `show ip route ospf` |
| Denied prefix still appears in R3 route table | Confirm the list is attached under `router ospf 10`; confirm exact prefix/mask and sequence order |
| Permitted prefix also disappears | Check for missing permit statement or an overly broad deny; remember implicit deny |
| Prefix absent from route table but present in LSDB | This is expected for this local OSPF distribute-list use |
| Command rejected | IOS feature support and command syntax vary by platform/image; check `distribute-list ?` under OSPF configuration |

Useful commands:

```cisco
show running-config | section router ospf
show running-config | include prefix-list|distribute-list
show ip prefix-list
show ip protocols
show ip route ospf
show ip ospf database
show ip ospf interface brief
show ip ospf neighbor
```

## 18. Knowledge check

1. Which router has the prefix-list applied?
2. Which exact network is denied?
3. Why is `permit 0.0.0.0/0 le 32` included?
4. What happens if the permit-all line is removed?
5. Does this filter remove the denied LSA from the OSPF database?
6. Do R1 and R2 automatically inherit R3's local route filter?
7. What is the difference between `0.0.0.0/0` and `0.0.0.0/0 le 32` in a prefix-list?

## 19. Suggested GitHub evidence

Create a repository folder named `OSPF-Prefix-List-Deny-Permit` and include:
- This README.
- The three router configuration files in `configs/`.
- A topology image or EVE-NG screenshot.
- Baseline and filtered `show ip route ospf` outputs from R3.
- `show ip prefix-list` output.
- `show ip ospf database` output showing the LSA remains present.
- A short note describing what changed and what did not change.

## 20. Important platform note

This is a classic Cisco IOS-style lab. Some IOS-XE, IOSv, Dynamips, and third-party images differ in supported OSPF filtering syntax. If `distribute-list prefix NAME in` is unavailable on your image, do not silently substitute a different command: identify the exact image/version and check its supported OSPF route-filtering features first.
