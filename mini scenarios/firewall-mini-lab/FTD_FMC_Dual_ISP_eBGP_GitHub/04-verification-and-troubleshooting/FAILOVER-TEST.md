# Controlled BGP Failover Test

## Objective

Verify that FTD can use the alternate BGP path when one eBGP session is withdrawn, while OSPF remains active as the independent IGP.

## Before the test

1. Confirm both FTD BGP neighbors are Established.
2. Confirm FTD receives `198.51.100.1/32` from R6 and R10.
3. Record which BGP path is best.
4. Confirm OSPF neighbors remain FULL.
5. Record a baseline:

```text
show bgp summary
show bgp 198.51.100.1
show route 198.51.100.1
show ospf neighbor
```

## Test A — Withdraw only the R6-to-FTD BGP neighbor

This test affects BGP only, not the physical interface or OSPF adjacency.

On R6:

```cisco
configure terminal
router bgp 65010
 neighbor 192.168.1.2 shutdown
end
```

Wait for BGP convergence. On FTD:

```text
show bgp summary
show bgp 198.51.100.1
show route 198.51.100.1
show ospf neighbor
```

Expected concept:

- R6's BGP session to FTD goes down.
- The R10 BGP session remains Established.
- FTD can use the route learned via R10 if that path remains valid.
- OSPF sessions should remain unchanged because the physical interfaces are not shut down.

## Restore R6 neighbor

On R6:

```cisco
configure terminal
router bgp 65010
 no neighbor 192.168.1.2 shutdown
end
```

Verify the session returns to Established.

## Test B — Withdraw only the R10-to-FTD BGP neighbor

On R10:

```cisco
configure terminal
router bgp 65020
 neighbor 192.168.2.2 shutdown
end
```

Verify FTD continues to receive the route via R6. Restore it:

```cisco
configure terminal
router bgp 65020
 no neighbor 192.168.2.2 shutdown
end
```

## Test C — Compare BGP with OSPF fallback

After recording the BGP-only failover tests, optionally administratively shut down both BGP peers while leaving OSPF active. If the OSPF route to `198.51.100.1/32` is valid and installed, the main routing table can fall back to OSPF (default AD 110) after the eBGP routes (default AD 20) disappear.

Do not shut down physical links for this protocol-only test. A physical shutdown would also affect OSPF and may disrupt the ECMP lab.

## Acceptance criteria

- [ ] R6 BGP neighbor shutdown causes only that BGP session to go down.
- [ ] R10 route remains available.
- [ ] OSPF neighbors remain FULL during the BGP-only failure.
- [ ] R6 BGP neighbor restored successfully.
- [ ] R10 BGP neighbor shutdown test completed.
- [ ] Both BGP neighbors return to Established.
