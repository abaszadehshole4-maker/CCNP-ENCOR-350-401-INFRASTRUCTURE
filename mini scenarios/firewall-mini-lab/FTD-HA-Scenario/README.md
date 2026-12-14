# Cisco FTD Active/Standby HA Lab

A working GitHub-style project for the FTD Active/Standby High Availability lab. The package preserves the interface roles confirmed by the user and separates confirmed values from proposed or unresolved values.

> **Project status: In progress.** This is a lab record and implementation plan, not proof that HA has been deployed or tested successfully.

## Folder structure

```text
ftd-ha-project/
├── README.md
├── 01-topology-and-addressing/
├── 02-isp-router-and-cloud/
├── 03-ftd-ha-workflow/
├── 04-verification-and-troubleshooting/
└── 05-evidence-and-documentation/
```

## Confirmed FTD interface roles

| Interface | FTD1 | FTD2 | Function |
|---|---|---|---|
| Management0/0 | `203.0.113.130` | `192.168.136.132` in supplied drawing; verify | Management |
| GigabitEthernet0/0 | `10.10.10.1` | `10.10.10.2` | Inside |
| GigabitEthernet0/1 | IP/subnet TBD | IP/subnet TBD | HA failover link |
| GigabitEthernet0/2 | IP/subnet TBD | IP/subnet TBD | HA stateful link |
| GigabitEthernet0/3 | `192.168.1.2/24` in supplied drawing | TBD; drawing label conflicts | Outside |

FTD1 Management0/0 `203.0.113.130` and the Inside addresses were confirmed directly by the user. The FTD2 management address is copied from the supplied topology drawing and is not yet confirmed by the user.

## ISP router design - proposed, not configured

- Keep the existing Outside switch and both FTD G0/3 connections.
- Add R6 G0/0 to that same Outside switch.
- Proposed R6 G0/0 address: `192.168.1.1/24`.
- R6 G0/1 is the optional upstream interface. Its EVE Cloud mapping, address, and gateway are not known.
- The user's EVE Network menu showed Bridge and Cloud0-Cloud9, but no NAT option.
- Do not disconnect existing management Cloud connections or repurpose Cloud0 unless its purpose and network mapping are known.
- Without a verified upstream Cloud, R6 can still act as a lab-side router on the Outside segment, but external/Internet reachability is not established.

See [02-isp-router-and-cloud](02-isp-router-and-cloud/README.md) before connecting or configuring R6.

## Important unresolved items

1. Confirm FTD2 Management0/0 address and management reachability to FMC.
2. Confirm FTD1 and FTD2 G0/1 failover-link addresses and subnet.
3. Confirm FTD1 and FTD2 G0/2 stateful-link addresses and subnet.
4. Resolve the Outside annotation on the original drawing: it shows FTD2 as `192.168.3.0/24`, which is not a usable host address and does not match the `192.168.1.0/24` Outside segment.
5. Confirm whether `192.168.1.3/24` is the intended FTD2 Outside peer address. It was discussed only as a proposal, not verified as configured.
6. Identify an available Cloud0-Cloud9 mapping for R6 G0/1, if external connectivity is required.
7. Recheck the old drawing's `192.168.10.0/24` failover annotation. The user has confirmed G0/1 as Failover and G0/2 as Stateful; no HA-link IPs have yet been confirmed.

## Working rules

- Do not change the interface roles: G0/0 Inside, G0/1 Failover, G0/2 Stateful, G0/3 Outside.
- Preserve the existing Outside switch and management Cloud connections.
- Do not invent link addresses, upstream gateways, or Cloud mappings.
- Keep proposed values clearly marked until configured and verified.
- Take screenshots of the FMC HA wizard, interface assignments, deployment status, and verification outputs as evidence.

## Suggested implementation order

1. Record the current management and interface state on both FTDs.
2. Resolve the management-address discrepancy and ensure FMC reachability.
3. Confirm failover and stateful link addressing.
4. Confirm the Outside peer address and connect R6 G0/0 to the existing Outside switch.
5. Decide whether an upstream Cloud is available; configure R6 G0/1 only after the network mapping is known.
6. Complete the FMC HA workflow and deploy.
7. Verify Active/Standby status, interface health, failover behavior, and traffic continuity.

See the five numbered folders for the detailed runbooks, CSV plan, command checklist, and evidence checklist.
