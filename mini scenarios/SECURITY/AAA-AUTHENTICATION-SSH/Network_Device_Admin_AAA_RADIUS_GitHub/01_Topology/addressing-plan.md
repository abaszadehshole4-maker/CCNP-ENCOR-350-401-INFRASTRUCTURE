# Topology and addressing plan

## Existing single-subnet design

All three lab systems use the same existing VMware VMnet8 subnet: `192.168.110.0/24`.

| System | Location | Role | Address | Notes |
|---|---|---|---|---|
| DC01 | VMware Workstation VM | Windows Server 2022; AD DS/DNS/NPS | `192.168.110.10/24` | Existing server |
| PC01 | VMware Workstation VM | Windows 10; SSH client | `192.168.110.139/24` | Confirm current address with `ipconfig` |
| SW1 | EVE-NG node | Cisco switch; RADIUS client; SSH server | `192.168.110.20/24` | Proposed; check for duplicate before assigning |
| VMnet8 gateway | VMware virtual network | NAT gateway | `192.168.110.2` | Existing gateway |

SW1 is a Layer 2 switch with a management SVI in VLAN 110. The port connected to Cloud0 is an access port in VLAN 110. A single physical/logical switch port provides the bridge into the VMnet8 segment.

## EVE-NG canvas

Only one emulated network-device node is needed: SW1. Add Cloud0 as the external-network connector and connect it to one SW1 Ethernet port. Cloud0 is not a router/switch node; it bridges the lab to the EVE VM's first network adapter.

```text
                  VMware Workstation – VMnet8
                    192.168.110.0/24
       +------------------+       +----------------------+
       | PC01 Windows 10  |       | DC01 Windows Server  |
       | 192.168.110.139  |       | 192.168.110.10       |
       | SSH client       |       | NPS / RADIUS server  |
       +---------+--------+       +-----------+----------+
                 |                            ^
                 | SSH / TCP 22               | RADIUS / UDP 1812
                 |                            | (1813 accounting)
                 |                  +---------+---------+
                 +------------------| VMware VMnet8 LAN |
                                    +---------+---------+
                                              |
                                      EVE VM adapter 1
                                      attached to VMnet8
                                              |
                                         EVE Cloud0
                                         (pnet0 bridge)
                                              |
                                    SW1 Ethernet port
                                    access VLAN 110
                                              |
                                      SW1 SVI Vlan110
                                      192.168.110.20
```

## Important EVE/VMware mapping

- In VMware Workstation, open the EVE-NG VM settings and check **Network Adapter 1**. It must connect to **VMnet8** for Cloud0/pnet0 to bridge into the existing `192.168.110.0/24` network.
- In EVE-NG, Cloud0 is bridged to the EVE VM's primary/first network adapter (pnet0).
- Connect one SW1 port to Cloud0.
- Do not add PC01 or DC01 as EVE nodes. They remain external VMware VMs.
- If EVE-NG is not attached to VMnet8, stop and correct the EVE VM network mapping before configuring RADIUS. Do not create a new subnet as a workaround for this lab.

## Address and connectivity checks

Before assigning `192.168.110.20`, confirm it is unused. On PC01 and DC01, run `ipconfig`. From SW1, test `ping 192.168.110.10` and `ping 192.168.110.139`. From PC01, test `ping 192.168.110.20` after the SVI is up.
