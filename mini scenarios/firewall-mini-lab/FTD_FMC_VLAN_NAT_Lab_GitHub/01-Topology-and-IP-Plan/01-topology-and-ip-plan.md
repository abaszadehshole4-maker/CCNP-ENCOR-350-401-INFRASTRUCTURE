# 1. Topology and IP plan

## 1.1 Logical topology

```text
            Corporate PC (example: 10.10.10.10/24)
                         |
            Guest PC (example: 10.20.20.10/24)
                         |
             Windows Server / server hosts
                 (10.30.30.0/24)
                         |
                 Access / VLAN switch
                         |
        FTD G0/0 (physical parent; no IP / no zone)
          | VLAN 10       | VLAN 20       | VLAN 30
          |               |               |
       G0/0.10         G0/0.20         G0/0.30
       Corporate       Guest           Server
       10.10.10.1      10.20.20.1      10.30.30.1
          \               |              /
           \____________ FTD ___________/
                         G0/1
                 OUTSIDE 192.168.1.2/24
                         |
                  ISP router (next-hop
                    address VERIFY)
                         |
                 Upstream / R6 router
                         |
                 R6 Loopback0 (address
                    VERIFY: .1 or .10)
```

This is a logical diagram. Confirm the actual switch cabling and the ISP-to-R6 link from the current EVE-NG topology before using interface-specific commands.

## 1.2 Interface and VLAN table

| FTD interface | Role | Address | Security zone | Status / note |
|---|---|---|---|---|
| `G0/0` | Physical parent | No IP | No zone | Keep enabled; carries VLAN-tagged subinterfaces. |
| `G0/0.10` | VLAN 10 Corporate | `10.10.10.1/24` | `CORPORATE-ZONE` | Confirmed by user. |
| `G0/0.20` | VLAN 20 Guest | `10.20.20.1/24` | Exact current Guest zone name: VERIFY | Confirmed by user. |
| `G0/0.30` | VLAN 30 Server | `10.30.30.1/24` | Exact current Server zone name: VERIFY | Confirmed by user. |
| `G0/1` | Outside | `192.168.1.2/24` | Outside zone assigned to G0/1 | User confirmed interface is enabled and has this address. Object name must be selected exactly as shown in FMC. |
| `Management0/0` | FMC management | Existing management settings | Management | Preserve. Do not change as part of data-plane NAT/routing. |

**Important:** There is no `G0/0.1` in the current topology. The three inside subinterfaces are `.10`, `.20`, and `.30`.

## 1.3 Address plan

| Segment | VLAN | Subnet | FTD gateway | Example endpoint |
|---|---:|---|---|---|
| Corporate | 10 | `10.10.10.0/24` | `10.10.10.1` | `10.10.10.10` (test PC example) |
| Guest | 20 | `10.20.20.0/24` | `10.20.20.1` | `10.20.20.10` (used in Guest test) |
| Server | 30 | `10.30.30.0/24` | `10.30.30.1` | Windows Server address: VERIFY within this subnet |
| Outside link | — | `192.168.1.0/24` | FTD `192.168.1.2` | ISP router interface: VERIFY; `192.168.1.1` is only a proposed example |
| R6 loopback | — | Host route `/32` | — | VERIFY whether `198.51.100.1` or `198.51.100.10` |

## 1.4 Addressing rules

- The network object for Corporate must be `10.10.10.0/24`, not `10.10.10.1/24`.
- The network object for Guest must be `10.20.20.0/24`.
- The network object for Server must be `10.30.30.0/24`.
- `192.168.1.2` is the FTD G0/1 interface address; it is the proposed PAT address when Destination Interface IP is selected.
- Do not use `192.168.1.1` as the ISP gateway until it is confirmed on the ISP router.
- A next-hop gateway is a host IP, not a `/24` network. If FMC requires an object, use a **Host** object containing the confirmed single IP (without `/24`).

## 1.5 Known test status

| Test | Last recorded status |
|---|---|
| Corporate PC → `10.10.10.1` | Gateway reachability was part of the Corporate checks. |
| Corporate VLAN 10 NAT path | User reports Corporate VLAN 10 is working. Record the exact target and final test output in the evidence log. |
| Guest PC `10.20.20.10` → `10.20.20.1` | Successful. |
| Guest PC → R6 loopback | Not successful at last recorded test. |
| Server VLAN → R6 loopback | Not confirmed. |
