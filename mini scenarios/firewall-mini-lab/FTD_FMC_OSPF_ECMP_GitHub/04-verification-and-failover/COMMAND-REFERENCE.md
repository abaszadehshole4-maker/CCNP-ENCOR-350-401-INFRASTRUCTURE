# Verification command reference

## FTD Diagnostic CLI

From the FTD CLI prompt `>`:

```text
system support diagnostic-cli
```

Then:

```text
enable
```

Use the blank enable password only if it is still blank in the lab. The privileged prompt should be `firepower#`.

### FTD checks

```text
show interface ip brief
show ospf neighbor
show ospf interface NEW-ISP1-TO-FTD
show ospf interface NEW-ISP2-TO-FTD
show route 198.51.100.1
show route 10.10.10.0
show route 10.20.20.0
show route 10.30.30.0
show ospf database
show ospf database external
show nat detail
show xlate
```

### IOS router checks (R6, R9, R10)

```cisco
show ip interface brief
show ip ospf neighbor
show ip ospf interface
show ip route ospf
show ip route 198.51.100.1
show ip route 10.10.10.0
show ip route 10.20.20.0
show ip route 10.30.30.0
show ip ospf database
show ip ospf database external
```

## What the key route fields mean

Example based on the user's pre-ECMP FTD output:

```text
Routing entry for 198.51.100.1 255.255.255.255
Known via "ospf 1", distance 110, metric 21, type intra area
Last update from 192.168.1.1 on NEW-ISP1-TO-FTD
* 192.168.1.1 ... via NEW-ISP1-TO-FTD
Route metric is 21, traffic share count is 1
```

- `ospf 1`: OSPF process 1 on FTD.
- `distance 110`: administrative distance of the selected OSPF route.
- `metric 21`: complete OSPF path metric as calculated by FTD.
- `192.168.1.1`: R6 next hop.
- `NEW-ISP1-TO-FTD`: egress interface.
- `traffic share count 1`: only one path was installed in this pre-ECMP observation.

## Expected after successful ECMP installation

- Two routing descriptor blocks for the same `/32` prefix.
- One next hop `192.168.1.1` via `NEW-ISP1-TO-FTD`.
- One next hop `192.168.2.1` via `NEW-ISP2-TO-FTD`.
- Both routes have equal cost (expected 21 in this lab).
- Traffic-share count may display 2.

If BGP is active and advertising the same `/32`, the selected route may be BGP rather than OSPF because eBGP has a lower default administrative distance. Verify protocol state before interpreting the route table.
