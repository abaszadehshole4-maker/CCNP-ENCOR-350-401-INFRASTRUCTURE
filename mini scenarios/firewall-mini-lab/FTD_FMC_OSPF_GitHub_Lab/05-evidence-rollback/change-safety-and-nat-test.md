# 05 — Evidence, Change Safety, NAT Test, and Rollback

## A. Evidence checklist

Capture screenshots or save terminal output for these checkpoints:

- [ ] EVE-NG topology showing FTD G0/1–R6 E0/0, R6 E0/1–R9 E0/0.
- [ ] R6 `show ip interface brief`.
- [ ] R9 `show ip interface brief`.
- [ ] R6 `show ip ospf neighbor` showing R9 FULL.
- [ ] R9 `show ip ospf neighbor` showing R6 FULL.
- [ ] FMC OSPF Process 1 and Router ID `10.255.255.1`.
- [ ] FMC Area 0 entry using network `192.168.1.0/24`.
- [ ] FMC Prefix List `PL-OSPF-FTD-VLANS` with the three /24 prefixes.
- [ ] FMC Route Map `RM-OSPF-CONNECTED-VLANS` matching that prefix list.
- [ ] FMC Connected redistribution entry for Process 1, Subnets enabled, Metric Type 2, route map attached.
- [ ] FTD `show ospf neighbor` showing R6.
- [ ] FTD route for `198.51.100.1/32` with OSPF route code.
- [ ] R6 and R9 route tables showing the three VLAN routes after redistribution.
- [ ] OSPF external database evidence if R6's Corporate static route hides the OSPF route in the RIB.

## B. Safe order for NAT disablement

Do not disable NAT before return routing is available. The safe order is:

1. Complete OSPF adjacency among FTD, R6 and R9.
2. Confirm FTD learns R9 Loopback0.
3. Configure Connected redistribution from FTD for Corporate, Guest and Server /24 networks.
4. Verify R6 and R9 receive all three OSPF external routes (or confirm relevant external LSAs where a static route masks one in RIB).
5. Verify ACP permits the specific test traffic.
6. Only then temporarily disable the three Dynamic PAT rules in FMC.
7. Deploy the NAT policy change to the actual managed device `FTD`.
8. Test original-source traffic and inspect return routing.

### Disable NAT rules through FMC (do not use an unsupported CLI shortcut)

- Go to `Devices > NAT` and edit the assigned policy (previously named `FTD1-NAT-POLICY`).
- Identify the three Dynamic Manual PAT rules by their original source network, not just by description:
  - `10.10.10.0/24`
  - `10.20.20.0/24`
  - `10.30.30.0/24`
- Use the rule State/Enable control (or the right-click State > Disable action if shown in your FMC UI) to disable those three rules. Do not delete the policy or rules.
- Save the NAT policy and deploy to managed device `FTD`.
- Confirm deployed state before testing.
- To restore PAT, enable the same three rules, Save, and Deploy again.

The exact context-menu wording can vary slightly by FMC maintenance release. Confirm the state column shows Disabled before deploying.

## C. Static route on R6 — do not remove prematurely

The user previously reported a static route for Corporate VLAN 10 on R6. Inspect it first:

```cisco
show running-config | include ^ip route
show ip route 10.10.10.0
show ip ospf database external
```

A static route normally has a lower administrative distance than OSPF, so R6 may keep the static route in the routing table while the OSPF external LSA is present. R9 can still learn the OSPF external LSA. Do not remove the static route until the OSPF advertisement is confirmed and the lab is ready for a controlled replacement test.

If you later remove it, use the exact `no ip route ...` line that corresponds to the route actually present in `show running-config`. Do not guess its mask or next hop.

## D. Rollback plan

If OSPF redistribution causes an unexpected result:

1. In FMC, remove or disable only the Connected redistribution entry for OSPF Process 1, or restore the previous OSPF policy snapshot.
2. Save and Deploy to `FTD`.
3. Keep the existing OSPF adjacency configuration unless the issue is the adjacency itself.
4. Re-enable the three Dynamic PAT rules in FMC if they were disabled; Save and Deploy.
5. Restore only the static route(s) that were intentionally removed, using the exact saved configuration.
6. Verify `show route`, `show ospf neighbor`, and the three test paths.

## E. Scope boundaries

This package documents Scenario 1 only: FTD—R6—R9 in series. It does not configure the later Scenario 2 with a third router directly connected to FTD G0/2. Keep G0/2 out of this Scenario 1 OSPF configuration unless the topology is deliberately extended later.
