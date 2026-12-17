# 2. FMC objects and security zones

## 2.1 Preserve existing interface configuration

Do not rebuild the interfaces as part of the ACP/NAT cleanup.

- `G0/0` is the physical parent. It has no IP and no security zone. Keep it enabled.
- `G0/0.10` has `10.10.10.1/24` and belongs to `CORPORATE-ZONE`.
- `G0/0.20` has `10.20.20.1/24` and belongs to the existing Guest zone.
- `G0/0.30` has `10.30.30.1/24` and belongs to the existing Server zone.
- `G0/1` has `192.168.1.2/24` and belongs to the Outside zone.
- Preserve `Management0/0`.

A security zone is assigned to the logical subinterface, not the physical parent in this design. In FMC Object Management, the hierarchy may show a zone, then the managed device `FTD`, then the interface display name (for example `CORPVLAN 10` or `OUTSIDE`). The child interface display name can differ from the hardware interface identifier.

## 2.2 Verify the exact zone names

In FMC, open **Objects → Object Management → Interface**.

Check that each expected zone expands to the managed device `FTD` and the correct interface. The user has seen the Outside zone label rendered with different suffixes in separate places (including `OUTSIDE-ZONE-FTD1` and `OUTSIDE-ZONE-FTD`). Do not guess which one is active: use the exact zone that is actually assigned to `G0/1` in Device Management and appears with `G0/1` in Object Management. The same object must be selected consistently in ACP and NAT.

For Guest and Server, record the exact object names from FMC before creating rules. Do not invent names or create duplicate zones.

## 2.3 Create these network objects

Path: **Objects → Object Management → Network → Add Network**.

Create each object as follows:

| Object name | Type | Network / address | Description |
|---|---|---|---|
| `CORP-VLAN10-NET` | Network | `10.10.10.0/24` | Corporate Users VLAN 10 |
| `GUEST-VLAN20-NET` | Network | `10.20.20.0/24` | Guest Users VLAN 20 |
| `SERVER-VLAN30-NET` | Network | `10.30.30.0/24` | Server VLAN 30 |
| `R6-LOOPBACK0` | Host | VERIFY exact R6 Loopback0 IP | R6 ping-test destination |
| `ISP-GATEWAY` | Host | VERIFY actual ISP address on FTD-facing link | FTD data-plane default-route next hop; create only after confirmation |

For the R6 object, first run on R6:

```cisco
show ip interface brief
```

The conversation used both `198.51.100.1` and `198.51.100.10`; do not create the host object until the actual Loopback0 address is verified.

For the ISP gateway object, the proposed value `192.168.1.1` is not confirmed. Verify the ISP interface connected to FTD G0/1. If the confirmed next hop is `192.168.1.1`, create a **Host** object with address `192.168.1.1`, not a Network object with `192.168.1.0/24`.

## 2.4 Objects not to use blindly

- `INSIDE-NET`: the user reported this existing object had no IP/network value. Do not use it as an Original Source in the Corporate NAT rule.
- Old or generic objects: do not delete them until checking whether another ACP, NAT policy, or device configuration references them.
- Zone name versus interface name: `CORPORATE-ZONE` is the security-zone object; `CORPVLAN 10` is the interface display name under the device hierarchy. Select the zone object in ACP/NAT, not a similarly named empty object.

## 2.5 Corporate ACP rule (minimum ping test)

The assigned access control policy is named `FTD-LAB-BASE-ACP`.

Open **Policies → Access Control → FTD-LAB-BASE-ACP**. Use or edit the intended Corporate test rule. Do not create duplicates if an equivalent rule already exists.

| ACP field | Intended value |
|---|---|
| Rule name | `LAB-CORP-TO-R6-PING` |
| Action | Allow |
| Source zone | `CORPORATE-ZONE` |
| Destination zone | Exact Outside security zone assigned to `G0/1` |
| Source network | `CORP-VLAN10-NET` |
| Destination network | `R6-LOOPBACK0` (after verifying its host IP) |
| Protocol | ICMP |
| ICMP type | Echo Request (type 8), if the rule editor asks for type |
| Logging | Log at end of connection, if available and desired for troubleshooting |

Place the rule above any broader rule that would block the same traffic. Keep the ACP default action restrictive (for example, Block) unless the lab has a deliberate reason otherwise.

## 2.6 Guest and Server ACP rules

If Guest and Server are intended to ping the R6 loopback during testing, create separate narrowly scoped rules using:

- Guest source zone: exact zone assigned to `G0/0.20`; source network `GUEST-VLAN20-NET`.
- Server source zone: exact zone assigned to `G0/0.30`; source network `SERVER-VLAN30-NET`.
- Destination zone: exact Outside zone assigned to `G0/1`.
- Destination network: `R6-LOOPBACK0`.
- Protocol: ICMP Echo Request for the ping test.

Do not make Guest-to-Corporate or Guest-to-Server access permissive just to make the R6 ping work. ACP permits traffic; NAT does not grant permission.
