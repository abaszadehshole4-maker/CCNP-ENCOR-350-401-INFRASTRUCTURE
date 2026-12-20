# FMC – configure OSPF Area 0 on FTD

## Objective

Enable OSPF Process 1 on the FTD Global virtual router and form adjacencies over both outside links:

- `NEW-ISP1-TO-FTD` / `192.168.1.0/24` toward R6.
- `NEW-ISP2-TO-FTD` / `192.168.2.0/30` toward R10.

## A. Confirm interface prerequisites

In FMC, open **Devices > Device Management > edit FTD > Interfaces**.

Confirm:

| FTD interface | Logical name | IPv4 address | Mode | Security Zone |
|---|---|---|---|---|
| G0/1 | `NEW-ISP1-TO-FTD` | `192.168.1.2/24` | Routed | `OUTSIDE-ZONE-FTD1` |
| G0/2 | `NEW-ISP2-TO-FTD` | `192.168.2.2/30` | Routed | `OUTSIDE2-ZONE` |

Do not change the security-zone assignments merely to configure OSPF. Keep both interfaces in the Global virtual router.

## B. Create network objects used by the OSPF area

In **Objects > Object Management > Network**, create or verify:

### Object 1

- Name: `OSPF-FTD-R6-LINK`
- Type: Network
- Network: `192.168.1.0/24`
- Description: FTD G0/1 to R6 Ethernet0/0

### Object 2

- Name: `OSPF-FTD-R10-LINK`
- Type: Network
- Network: `192.168.2.0/30`
- Description: FTD G0/2 to R10 Ethernet0/0

Do not use `192.168.1.0/30` for the FTD–R6 link. Its confirmed mask is `/24`.

## C. Configure OSPF Process 1

1. Navigate to **Devices > Device Management**.
2. Edit the managed device named `FTD`.
3. Open **Routing**.
4. Select the **Global** virtual router.
5. Open **OSPF**.
6. Enable OSPF Process `1`.
7. Set the router ID to `10.255.255.1` (manual router ID).
8. Select the appropriate OSPF role for the current design. If connected-route redistribution is used later, FTD must operate as an ASBR as required by the FMC workflow.

## D. Configure Area 0

1. In the OSPF area section, add or edit Area `0`.
2. Use a normal (non-stub) area for this lab.
3. Add `OSPF-FTD-R6-LINK` to the selected networks.
4. Add `OSPF-FTD-R10-LINK` to the same Area 0 selected networks.
5. Save the area.
6. Save the Routing page.
7. Deploy the FTD configuration.

## E. Verify on FTD

Open the FTD console. If at the ordinary FTD prompt `>`, enter:

```text
system support diagnostic-cli
```

Then enter:

```text
enable
```

At `firepower#`, verify:

```text
show ospf neighbor
show ospf interface NEW-ISP1-TO-FTD
show ospf interface NEW-ISP2-TO-FTD
show route 198.51.100.1
```

Expected neighbors:

- R6 router ID `10.255.255.6` via `192.168.1.1` on `NEW-ISP1-TO-FTD` – FULL.
- R10 router ID `10.255.255.10` via `192.168.2.1` on `NEW-ISP2-TO-FTD` – FULL.

## OSPF route metric observed in the lab

The initial FTD route to R9 Loopback0 was reported as:

- Prefix: `198.51.100.1/32`
- Learned via OSPF process 1
- Administrative distance: 110
- Metric: 21
- Next hop: `192.168.1.1`
- Interface: `NEW-ISP1-TO-FTD`
- Traffic share count: 1

The OSPF cost on each FTD outside interface was reported as 10. R10 reported an OSPF route metric of 11 toward the R9 loopback. Thus the expected path through R10 is also `10 + 11 = 21`. Confirm the actual full metric in FTD's routing table; do not rely on arithmetic alone.
