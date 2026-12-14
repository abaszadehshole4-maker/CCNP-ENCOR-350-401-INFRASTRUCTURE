# 04 - Verification and Troubleshooting

Use read-only checks first. Do not change interface configuration while diagnosing FMC reachability or HA state.

## Read-only FTD checks used or requested in this lab

Run these on each FTD and record which device produced the output.

```text
show interface ip brief
show network
show managers
```

If using the diagnostic CLI for a specific command, enter the appropriate diagnostic shell as supported by the installed FTD version. Do not assume the same command context for every prompt.

## What to record

| Check | Expected record |
|---|---|
| Device identity | FTD1 or FTD2, hostname/serial if displayed |
| Management | Address, mask, gateway, manager/FMC registration |
| Inside G0/0 | FTD1 `10.10.10.1`; FTD2 `10.10.10.2` |
| Failover G0/1 | Interface state and confirmed peer addressing |
| Stateful G0/2 | Interface state and confirmed peer addressing |
| Outside G0/3 | Actual address on each unit and switch connectivity |
| HA state | Active/Standby and synchronization status in FMC/FTD |

## Troubleshooting order

1. Verify physical/link state and interface identity.
2. Verify Management0/0 address, mask, gateway, and FMC reachability.
3. Verify the peer is visible/registered in FMC.
4. Verify G0/1 is the failover link and G0/2 is the stateful link on both devices.
5. Verify the G0/1 and G0/2 link addresses and that the links are up.
6. Verify the Outside switch segment and eliminate IP/subnet conflicts.
7. Review the HA wizard summary and deployment messages.
8. Check Active/Standby state and synchronization before traffic testing.

## Current known discrepancies

- FTD1 Management0/0: latest user verification is `203.0.113.130`; older CLI/drawing values differ.
- FTD2 Management0/0: the supplied drawing shows `192.168.136.132`; verify on the live device.
- FTD2 Outside: source drawing shows `192.168.3.0/24`, which conflicts with the shared Outside switch subnet `192.168.1.0/24`.
- Older drawing's `192.168.10.0/24` failover annotation is not confirmed as the actual G0/1 subnet.
- EVE Network menu showed Bridge and Cloud0-Cloud9, not NAT. Cloud mapping for R6 G0/1 is unknown.

## Evidence to capture

- `show interface ip brief` on FTD1 and FTD2.
- `show network` on FTD1 and FTD2.
- `show managers` on FTD1 and FTD2.
- FMC HA wizard summary before deployment.
- FMC HA status after deployment.
- A controlled failover test result, only after HA is healthy.
