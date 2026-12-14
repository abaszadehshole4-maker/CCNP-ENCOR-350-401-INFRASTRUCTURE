# 03 - FTD Active/Standby HA Workflow

## Lab objective

Build an Active/Standby FTD HA pair managed through FMC while preserving the current interface roles and existing management reachability.

## Role map - do not change

| Interface | Confirmed role |
|---|---|
| Management0/0 | Device management / FMC reachability |
| G0/0 | Inside |
| G0/1 | HA Failover link |
| G0/2 | HA Stateful link |
| G0/3 | Outside |

The user has confirmed FTD1 is intended as Primary/Active and FTD2 as Secondary/Standby.

## Before continuing in FMC

1. Record the current Management0/0 addresses and gateways on both FTDs.
2. Confirm both FTDs remain reachable/registered in FMC.
3. Confirm the Inside interface addresses: FTD1 `10.10.10.1`, FTD2 `10.10.10.2`.
4. Confirm the G0/1 failover-link IP addresses and subnet. These are not recorded yet.
5. Confirm the G0/2 stateful-link IP addresses and subnet. These are not recorded yet.
6. Resolve the FTD2 Outside address. The source drawing's `192.168.3.0/24` annotation conflicts with the Outside switch network `192.168.1.0/24` and is not a usable host address.
7. Preserve the current management Cloud connections.

## HA wizard sequence - high-level record

The precise labels can vary by FMC/FTD software release. Follow the workflow presented by the installed FMC version.

1. Open **Devices > Device Management**.
2. Select the intended primary FTD and start the High Availability workflow.
3. Select the secondary FTD as the peer.
4. Confirm the Active/Standby relationship and device identity.
5. Assign the dedicated failover and stateful interfaces according to the confirmed map:
   - G0/1 = Failover.
   - G0/2 = Stateful.
6. Review the monitored-interface section. The user previously located/completed this section, but the exact selected interfaces were not recorded in the conversation. Verify the selected data interfaces before saving.
7. Review all interface mappings and IP details. Do not substitute the management interface for a data/HA link.
8. Review the summary carefully before creating/deploying the HA pair.
9. After deployment, verify Active/Standby status and synchronization before testing traffic or failover.

## Monitored interfaces

The Monitored Interfaces page was located by the user and they reported completing that stage. The actual selected list is not captured in the project record. Verify the selected interfaces in FMC. For this topology, evaluate the operational data interfaces (Inside G0/0 and Outside G0/3) according to the intended failover behavior. Do not change the confirmed purposes of G0/1 or G0/2.

## Addressing cautions

- For the Inside network, the recorded device addresses are FTD1 `10.10.10.1` and FTD2 `10.10.10.2`.
- Failover G0/1 addressing is TBD.
- Stateful G0/2 addressing is TBD.
- Outside G0/3 addressing is not fully reconciled; FTD1 `192.168.1.2/24` is shown in the drawing, while FTD2 requires confirmation.
- Do not infer the HA link subnet from the older `192.168.10.0/24` annotation in the source drawing; the diagram's lower G0/0 connections conflict with the user's confirmed G0/0 Inside role.

## Completion criteria

- Both FTDs appear in FMC and the HA relationship is established.
- FTD1 shows Active and FTD2 shows Standby.
- Failover and stateful links are up and synchronization is healthy.
- Monitored data interfaces have the intended status.
- A controlled failover test is successful and service returns to the expected state.
- Screenshots/command outputs are saved in `05-evidence-and-documentation/evidence/`.
