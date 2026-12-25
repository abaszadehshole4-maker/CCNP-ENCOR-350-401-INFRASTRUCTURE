# 1. Topology and physical connections

## Data-plane connections

| From | Interface | To | Interface | Purpose |
|---|---|---|---|---|
| Cloud0 (VMware VMnet8 mapping) | EVE cloud link | R6 | Ethernet0/0 | Upstream connectivity |
| R6 | Ethernet0/1 | FGT1 | port1 | ISP-to-firewall WAN link |
| FGT1 | port2 | SW1 | trunk port | Carries VLAN 10, 20, and 30 |
| SW1 | access port | VPC1 | NIC | VLAN 10 |
| SW1 | access port | VPC2 | NIC | VLAN 10 |
| SW1 | access port | VPC3 | NIC | VLAN 20 |
| SW1 | access port | VPC4 | NIC | VLAN 30 |

The exact SW1 Ethernet interface numbers depend on the interfaces used in the EVE-NG canvas. The topology proposal used SW1 E0/0 as the trunk to FGT, E0/1 and E0/2 for the two employee VPCs, E0/3 for VPC3, and E1/0 for VPC4. Verify the actual node wiring before pasting interface-specific switch commands.

## Optional management connection

Cloud1 maps to VMware VMnet1 / host-only subnet `192.168.129.0/24`. It can connect to the FGT dedicated management interface to provide a separate GUI/SSH management path. This is independent of the forwarding path Cloud0 → R6 → FGT WAN. The management IP discussed in the earlier lab was `192.168.129.10`; verify the live assignment and avoid IP conflicts before using it.

## Logical diagram

```text
MANAGEMENT (optional and separate)
VMnet1 / Cloud1 192.168.129.0/24 ---- FGT dedicated management interface

DATA PATH
VMnet8 / Cloud0 192.168.110.0/24
       |
R6 E0/0 DHCP 192.168.110.142/24
R6 default route via 192.168.110.2
R6 E0/1 192.168.1.1/24
       |
FGT port1 192.168.1.2/24
FGT port2 (802.1Q trunk)
       |
SW1
 |------ access VLAN 10: VPC1 10.10.10.10/24, VPC2 10.10.10.11/24
 |------ access VLAN 20: VPC3 10.20.20.10/24
 `------ access VLAN 30: VPC4 10.30.30.10/24
```
