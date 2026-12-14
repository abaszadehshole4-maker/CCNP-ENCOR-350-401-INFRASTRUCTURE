# 01 - Topology and Addressing

## Logical topology

Use `ftd-ha-logical-topology.png` as the current logical reference. It records the interface roles confirmed by the user and marks unresolved values as TBD. The original drawing supplied by the user is preserved as `source-topology.webp`; it contains older or conflicting annotations and should be treated as a reference, not as the final address authority.

## Confirmed interface roles and values

| Device | Interface | Role | Current record | Status |
|---|---|---|---|---|
| FTD1 | Management0/0 | Management | `203.0.113.130` | User-verified |
| FTD2 | Management0/0 | Management | `192.168.136.132` | Appears in original drawing; verify |
| FTD1 | G0/0 | Inside | `10.10.10.1` | User-confirmed |
| FTD2 | G0/0 | Inside | `10.10.10.2` | User-confirmed |
| FTD1 | G0/1 | Failover | TBD | Role user-confirmed |
| FTD2 | G0/1 | Failover | TBD | Role user-confirmed |
| FTD1 | G0/2 | Stateful | TBD | Role user-confirmed |
| FTD2 | G0/2 | Stateful | TBD | Role user-confirmed |
| FTD1 | G0/3 | Outside | `192.168.1.2/24` | Shown in original drawing; verify current config |
| FTD2 | G0/3 | Outside | TBD | Original drawing label conflicts |

## Network notes

- Inside segment shown by the user's addressing: `10.10.10.0/24`.
- Outside segment shown in the drawing: `192.168.1.0/24`.
- Proposed R6 address on the Outside segment: `192.168.1.1/24`.
- Proposed FTD2 Outside address considered in discussion: `192.168.1.3/24`; not confirmed or configured.
- The source drawing labels FTD2 Outside as `192.168.3.0/24`. Do not configure this as an interface host address. Confirm the intended FTD2 Outside address in the FTD/FMC configuration.
- The source drawing labels `192.168.10.0/24` near the lower/failover area. Because the user's confirmed interface roles assign G0/0 to Inside and G0/1 to Failover, this subnet label must not be assumed to be the G0/1 failover subnet.
- G0/1 and G0/2 IP addresses/subnets remain unknown.

## Management-address reconciliation

The latest direct confirmation from the user is FTD1 Management0/0 `203.0.113.130`. The original drawing showed FTD1 as `192.168.136.131`, and an earlier pasted CLI output showed `203.0.113.131`. The current project record uses the user's latest confirmation (`203.0.113.130`) but flags the historical discrepancy for future verification. The drawing shows FTD2 Management0/0 as `192.168.136.132`; the user has not yet independently confirmed that value.

## Source files

- `ftd-ha-logical-topology.png` - updated logical diagram based on current confirmed roles.
- `source-topology.webp` - original user-provided drawing, preserved without edits.
- `ip-plan.csv` - machine-readable plan with status and notes.
