# BGP Path Selection & Route Policy Lab

**Author:** Sholeh  
**Platform:** EVE-NG · Cisco IOSv (or a compatible IOS image)  
**Main topics:** eBGP, iBGP, best-path selection, Weight, Local Preference, AS_PATH, ORIGIN, MED, prefix-lists, route-maps, route refresh, and verification.

> **What this lab is about:** R1 in customer AS 65001 learns the same destination prefix, `203.0.113.0/24`, through three provider paths. The lab demonstrates how BGP chooses one best path and how a routing policy can deliberately change that choice.

## Start here

1. Read [Lab objectives and learning outcomes](docs/00-Lab-Objectives.md).
2. Review [the topology and addressing](docs/01-Topology-and-Addressing.md).
3. Load the base router configurations from `configs/` into the EVE-NG nodes.
4. Complete the [baseline verification](docs/02-Baseline-and-BGP-Path-Selection.md).
5. Run the experiments in [the step-by-step experiment guide](docs/03-Path-Selection-Experiments.md), one at a time.
6. Use [route filtering and route-map exercises](docs/04-Route-Filtering-and-Route-Maps.md) and the [troubleshooting guide](docs/05-Verification-and-Troubleshooting.md).
7. Check [Cisco command references](docs/References.md) for platform-specific syntax.

## Topology

![BGP path-selection topology](topology/topology.png)

The topology has six routers and four autonomous systems:

| Router | AS | Role |
|---|---:|---|
| R1 | 65001 | Customer edge; peers with ISP1, ISP2, and R2 |
| R2 | 65001 | Second customer edge; receives ISP3 route and advertises it to R1 over iBGP |
| R3 | 65010 | ISP1 |
| R4 | 65020 | ISP2 |
| R5 | 65030 | ISP3 |
| R6 | 65100 | Destination/origin AS; originates the test prefixes |

R6 originates two prefixes:

- `203.0.113.0/24` — the main prefix used for path-selection experiments.
- `198.51.100.0/24` — a second prefix used to demonstrate route filtering.

Both prefixes are documentation address ranges and are used only inside this lab.

## What the lab should teach

- Establish and verify eBGP and iBGP sessions.
- Follow how R6's routes reach R1 through three provider paths.
- Distinguish the BGP table (`show ip bgp`) from the IP routing table (`show ip route`).
- Identify the BGP best path using the `*` and `>` markers.
- Change the best path with Weight, Local Preference, AS_PATH prepending, ORIGIN, and MED.
- Filter received and advertised prefixes with prefix-lists.
- Apply route-maps to selected prefixes while allowing other prefixes to pass unchanged.
- Refresh BGP policy without tearing down the neighbor session.

## Important: BGP table versus routing table

These commands answer different questions:

```cisco
show ip bgp 203.0.113.0
show ip route 203.0.113.0
```

- `show ip bgp 203.0.113.0` shows the BGP paths R1 knows for the prefix. A valid path is marked `*`; the selected best path is marked `>`.
- `show ip route 203.0.113.0` shows the route installed in the IP routing table. In this lab, only the selected BGP best path is normally installed. BGP multipath is not configured in the base configuration.

Therefore, seeing only `via 10.0.13.2` in `show ip route` does **not** mean R1 has no alternative BGP paths. It means the path through R3 is currently the route installed in the routing table. No PBR is needed for this normal BGP behaviour.

## Current lab status (based on evidence provided)

The supplied R1 routing-table output shows:

```text
B 198.51.100.0/24 [20/0] via 10.0.13.2
B 203.0.113.0/24 [20/0] via 10.0.13.2
```

This confirms that R1 has installed BGP routes for both prefixes through R3 (`10.0.13.2`). It does **not**, by itself, prove that the R4 and R2 paths are present in the BGP table or that all three BGP sessions are Established. To confirm that, collect:

```cisco
show ip bgp summary
show ip bgp 203.0.113.0
```

The evidence and its limits are recorded in `evidence/observed-results/R1-routing-table.md`. The lab should be marked **partially verified** until the neighbor summary and BGP table output are saved.

## Repository structure

```text
BGP_Path_Selection_GitHub/
├── README.md
├── configs/                  # Base configurations for R1–R6
├── topology/                 # EVE-NG .unl, DOT source, and topology image
├── docs/                     # Explanations and learning objectives
├── verification/             # Experiment index and command checklists
└── evidence/
    ├── observed-results/     # Actual output already shared
    └── screenshots/          # Add EVE-NG and console screenshots here
```

## EVE-NG import notes

The included `topology/bgp-path-selection.unl` references a common IOSv image name:

```text
vios-adventerprisek9-m.vmdk.SPA.156-2.T
```

If your EVE-NG server uses a different installed IOSv image name, adjust the `image=` value in the `.unl` file to match the image on your server. Interface names in the supplied configurations are `GigabitEthernet0/x`; confirm they match the imported node interfaces before pasting configurations.

## Study approach

Run one experiment at a time. Return to the base state before the next experiment, apply the policy on the router identified in the guide, refresh the correct BGP direction, and compare both the BGP table and the routing table. Save a screenshot of the command output for each experiment in `evidence/screenshots/`.
