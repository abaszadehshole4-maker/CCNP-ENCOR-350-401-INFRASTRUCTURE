# Verification Checklist

Run the checks in order. Save command outputs or screenshots after each successful stage.

## A. Interface and VLAN checks

On both switches:

```cisco
show ip interface brief
show vlan brief
show interfaces status
```

Expected:
- Fa0/3 and Fa0/4 are connected and assigned to the intended access VLANs.
- VLAN 2 and VLAN 4 exist.
- VLAN2 and VLAN4 SVIs become up/up once their VLAN has an active Layer 2 port.
- Port-channel1 has the expected /30 address and is up/up after bundling is successful.

## B. EtherChannel checks

On both switches:

```cisco
show etherchannel summary
show interfaces port-channel 1
show lacp neighbor
```

Expected:
- Port-channel 1 is present and in use.
- Fa0/1 and Fa0/2 are bundled as members (commonly shown with `(P)` in `show etherchannel summary`).
- Because this is a routed EtherChannel, many IOS versions show the Port-channel as Layer 3 / routed (often flag `R`). Exact display formatting varies by IOS image.

If the Port-channel is down or members are suspended, compare both ends: channel-group number, LACP mode, `no switchport`, speed/duplex and physical link state.

## C. OSPF neighbor checks

On both switches:

```cisco
show ip ospf neighbor
show ip ospf interface brief
show ip protocols
```

Expected:
- SwitchA sees neighbor router ID `2.2.2.2` on Port-channel1.
- SwitchB sees neighbor router ID `1.1.1.1` on Port-channel1.
- Neighbor state reaches FULL.
- Port-channel1 is in Area 0.
- User-facing SVIs are passive for OSPF neighbor formation.

## D. Routing-table checks

On SwitchA:

```cisco
show ip route ospf
show ip route 192.168.102.160
show ip route 192.168.103.176
```

Expected: SwitchA learns SwitchB's two LAN networks (`192.168.102.160/27` and `192.168.103.176/28`) as OSPF inter-area routes. Cisco IOS commonly marks these as `O IA`.

On SwitchB:

```cisco
show ip route ospf
show ip route 192.168.102.128
show ip route 192.168.103.160
```

Expected: SwitchB learns SwitchA's two LAN networks (`192.168.102.128/27` and `192.168.103.160/28`) as OSPF inter-area routes.

## E. Endpoint tests

First ping each PC's own default gateway. Then run the following tests:

| Source | Destination | Expected |
|---|---|---|
| PC1 | PC2 | Success |
| PC1 | PC3 | Success |
| PC1 | PC4 | Success |
| PC2 | PC3 | Success |
| PC2 | PC4 | Success |
| PC3 | PC4 | Success |

The first ping may time out while ARP resolves. Repeat the test before declaring failure.

## F. Evidence to capture

1. EVE-NG topology with all links up.
2. `show etherchannel summary` on SwitchA.
3. `show etherchannel summary` on SwitchB.
4. `show ip ospf neighbor` on SwitchA.
5. `show ip ospf neighbor` on SwitchB.
6. `show ip route ospf` on SwitchA.
7. `show ip route ospf` on SwitchB.
8. Endpoint IP configuration for PC1–PC4.
9. Successful cross-site ping tests.

## Troubleshooting order

1. Check physical links and interface shutdown state.
2. Check VLAN existence and access-port assignment.
3. Check `show etherchannel summary` and LACP compatibility.
4. Check Port-channel IP addressing and line protocol.
5. Check `ip routing` and SVI status.
6. Check OSPF network statements, area IDs, passive-interface settings and neighbor state.
7. Check the learned routes and endpoint default gateways.
8. Check PC masks, IP addresses and local firewall rules if routing is correct but ping fails.

## Evidence status

Do not mark the lab complete until the actual EVE-NG outputs and endpoint tests have been captured. Add your screenshots to the `screenshots` subfolder and record what each one proves in `Evidence_Log.md`.
