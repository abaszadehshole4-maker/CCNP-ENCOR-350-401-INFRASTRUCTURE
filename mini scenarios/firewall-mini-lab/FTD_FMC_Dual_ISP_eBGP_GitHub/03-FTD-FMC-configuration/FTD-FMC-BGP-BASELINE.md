# Configure BGP on FTD through FMC 7.3

## Objective

Enable BGP AS 65001 on the FTD Global virtual router and add two directly connected eBGP neighbors: R6 and R10.

## Before you begin

1. Confirm FTD is in routed firewall mode.
2. Confirm the virtual router is `Global`.
3. Confirm G0/1 and G0/2 are up/up with the actual lab addresses:
   - G0/1 / `NEW-ISP1-TO-FTD`: `192.168.1.2/24`.
   - G0/2 / `NEW-ISP2-TO-FTD`: `192.168.2.2/30`.
4. Confirm direct reachability to R6 (`192.168.1.1`) and R10 (`192.168.2.1`) using the existing working transit links.
5. Keep OSPF enabled. Do not remove OSPF or the ECMP-WAN-PATHS configuration.
6. Do not change PAT rules for this BGP control-plane configuration. The BGP peers use the outside interface IP addresses, not the inside VLAN source networks used by the PAT rules.

## Step 1 — Open the FTD routing configuration

In FMC:

1. Choose **Devices > Device Management**.
2. Find the managed device named **FTD** (not the older descriptive policy name `FTD1`).
3. Click Edit.
4. Open **Routing**.
5. Select the **Global** virtual router.

## Step 2 — Enable the BGP process

Under **General Settings**, open **BGP**.

Configure:

| Field | Value |
|---|---|
| Enable BGP | Checked |
| AS Number | `65001` |
| Router ID | Manual |
| Router ID IP | `10.255.255.1` |
| Log Neighbor Changes | Keep enabled (recommended/default) |

Save the BGP basic settings.

The router ID is an identifier; it does not need to be configured as an interface address. Use the same local AS and router ID consistently in your lab notes.

## Step 3 — Open BGP IPv4 neighbor settings

In the Routing page, under the **Global** virtual router:

1. Choose **BGP > IPv4**.
2. Open **Neighbor**.
3. Click **Add**.

### Neighbor 1 — R6 / ISP1

| Field | Value |
|---|---|
| Neighbor IP address | `192.168.1.1` |
| Remote AS | `65010` |
| Enabled address | Checked |
| Description | `R6-ISP1` |
| Shutdown administratively | Unchecked |
| BFD fallover | None / leave default |
| Incoming route map | None initially |
| Outgoing route map | None initially |
| Authentication | Disabled initially |
| Allow connection to neighbor not directly connected | Unchecked |
| Disable connection verification | Unchecked |

This peer is directly connected on `192.168.1.0/24`; do not configure eBGP multihop.

Click OK.

### Neighbor 2 — R10 / ISP2

Click Add again:

| Field | Value |
|---|---|
| Neighbor IP address | `192.168.2.1` |
| Remote AS | `65020` |
| Enabled address | Checked |
| Description | `R10-ISP2` |
| Shutdown administratively | Unchecked |
| BFD fallover | None / leave default |
| Incoming route map | None initially |
| Outgoing route map | None initially |
| Authentication | Disabled initially |
| Allow connection to neighbor not directly connected | Unchecked |
| Disable connection verification | Unchecked |

This peer is directly connected on `192.168.2.0/30`; do not configure eBGP multihop.

Click OK.

## Step 4 — Keep conservative baseline BGP settings

Under **BGP > IPv4 > General**:

- Keep External administrative distance at its default (20).
- Keep Internal at its default (200).
- Keep Local at its default (200).
- Keep Default Local Preference at 100.
- Keep **Number of Paths** at 1 for the initial best-path exercise.
- Do not enable redistribution.
- Do not enable route synchronization or advertise inactive routes for this lab.

Why Number of Paths = 1 initially? We first want to observe normal BGP best-path selection. BGP multipath is a later optional exercise and has additional path-attribute requirements.

## Step 5 — Do not add FTD network advertisements yet

For the first test, FTD only needs to receive `198.51.100.1/32` from R6 and R10. Do not add Corporate, Guest or Server prefixes in the initial baseline stage.

Do not configure `redistribute ospf 1` into BGP.

## Step 6 — Save and deploy

1. Save the Routing page.
2. Open **Deploy > Deployment**.
3. Select the actual managed device **FTD**.
4. Review the deployment preview.
5. Deploy the change.
6. Wait for successful deployment before verifying BGP.

## Step 7 — Verify on FTD Diagnostic CLI

Enter Diagnostic CLI if necessary:

```text
system support diagnostic-cli
```

Then enter privileged mode:

```text
enable
```

At `firepower#`:

```text
show bgp summary
show bgp 198.51.100.1
show route 198.51.100.1
show ospf neighbor
```

Expected BGP neighbors:

| Neighbor | Remote AS | Expected |
|---|---:|---|
| 192.168.1.1 | 65010 | Established |
| 192.168.2.1 | 65020 | Established |

The prefix count should normally show at least one route from each neighbor if R6 and R10 have learned and advertised R9's Loopback0.

## Notes about the FMC interface

The exact tab placement can differ slightly depending on whether the device uses the virtual-router-aware routing page. Use the Global virtual-router selection and the BGP IPv4 Neighbor settings. Cisco's official FMC 7.3 BGP guide is linked in `REFERENCES.md`.
