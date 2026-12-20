# Optional Phase 2 — Advertise FTD VLAN Networks into BGP

## Objective

After the basic BGP neighbor and remote Loopback test works, optionally advertise the connected FTD VLAN networks toward both upstream routers. This is needed if you want R9 to learn return routes to the internal VLANs through BGP in a no-NAT routing test.

Do not do this during the initial baseline peer test. Add one prefix at a time and verify what is sent and received.

## Prefixes to advertise

| Network object | Prefix | FTD interface |
|---|---|---|
| `CORP-VLAN10-NET` | 10.10.10.0/24 | G0/0.10 |
| `GUEST-VLAN20-NET` | 10.20.20.0/24 | G0/0.20 |
| `SERVER-VLAN30-NET` | 10.30.30.0/24 | G0/0.30 |

Confirm the objects use the exact masks and that the connected routes exist in FTD's Global routing table.

## FMC procedure

1. Open **Devices > Device Management > Edit FTD > Routing**.
2. Select **Global**.
3. Open **BGP > IPv4 > Networks**.
4. Click Add.
5. Select `CORP-VLAN10-NET` and click OK.
6. Add `GUEST-VLAN20-NET` and `SERVER-VLAN30-NET` only when ready.
7. Save and deploy.

A BGP network prefix is advertised only when a matching route exists in the device routing table. The FTD VLAN interfaces provide directly connected routes for these exact prefixes.

## Verify propagation

On FTD:

```text
show bgp
show bgp summary
```

On R6 and R10:

```cisco
show ip bgp 10.10.10.0
show ip bgp 10.20.20.0
show ip bgp 10.30.30.0
```

On R9:

```cisco
show ip bgp 10.10.10.0
show ip bgp 10.20.20.0
show ip bgp 10.30.30.0
show ip route bgp
```

Expected AS_PATHs at R9 may include:

- Via R6: `65010 65001`
- Via R10: `65020 65001`

Actual RIB installation can be affected by an existing static route or another preferred route. Inspect both `show ip bgp` and `show ip route`; a BGP path can be present in the BGP table but not selected in the routing table.

## NAT warning

Advertising internal prefixes does not automatically disable NAT. If the VLAN PAT rules remain enabled, traffic may still be translated when it leaves FTD. For an original-source routing test, disable only the relevant PAT rule in FMC, deploy, and confirm the result. Preserve the rules so they can be re-enabled later.

Do not remove the legacy Corporate static route on R6 until the BGP advertisement is proven to reach R9 and the return path is confirmed. A static route can remain preferred over BGP on the router that has it.
