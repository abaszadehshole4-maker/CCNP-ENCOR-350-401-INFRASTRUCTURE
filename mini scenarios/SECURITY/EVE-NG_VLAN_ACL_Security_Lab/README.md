# EVE-NG VLAN Segmentation and ACL Security Lab

## Project objective
Practice VLAN segmentation, inter-VLAN routing, and extended IPv4 ACL policy enforcement in an EVE-NG lab.

## Topology
The supplied topology image is stored in `01_Topology/ACL-Scenario-Original-Topology.webp`.

### Devices and links shown
- R1 connects upstream to the `Net` cloud on `e0/0`.
- R1 `e0/1` connects to switch SW `e0/0`.
- SW `e0/1` connects to VPC3 (IT Users, VLAN 10).
- SW `e0/2` connects to VPC4 (Admin/Web, VLAN 20).
- SW `e0/3` connects to VPC5 (Guest, VLAN 30).

### Addressing shown in the topology
| Segment | Gateway / network shown |
|---|---|
| Upstream Net | `192.168.110.2/24` (confirm whether this is the cloud-side gateway or R1 address) |
| VLAN 10 – IT Users | `192.168.10.0/24`, gateway `192.168.10.1` |
| VLAN 20 – Admin/Web | `192.168.20.0/24`, gateway `192.168.20.1` |
| VLAN 30 – Guest | `192.168.30.0/24`, gateway `192.168.30.1` |

The supplied ACL policy identifies the internal web server as `192.168.20.10`.

## Security policy
1. VLAN 30 (Guest): permit TCP HTTP (80) and HTTPS (443) only to `192.168.20.10`; deny other routed IP traffic.
2. VLAN 20 (Admin): deny traffic to VLAN 10 and VLAN 30; permit other destinations.
3. VLAN 10 (IT): no ACL is applied in this exercise.

**Important scope note:** The ACLs on R1 do not filter traffic switched locally between devices in the same VLAN. In particular, Admin-PC-to-web-server traffic within VLAN 20 does not traverse R1.

## Configuration and verification
- `02_Configurations/extended-acls-as-supplied.txt` contains the ACL commands provided for this project.
- `03_Documentation/ACL-Policy-and-Explanation.md` explains the policy, command meaning, assumptions, and testing approach.
- `04_Verification_Evidence/` is reserved for screenshots and test outputs.

## Interface-name check before applying
The topology drawing labels R1's switch-facing interface as `e0/1`, while the supplied ACL attachment commands use `GigabitEthernet0/0.20` and `GigabitEthernet0/0.30`.

Do not paste those interface commands unchanged until you verify the actual router interface and subinterface names with:
```cisco
show ip interface brief
show running-config | section interface
```
Use the actual VLAN subinterfaces that carry VLAN 20 and VLAN 30. The router-on-a-stick encapsulation and switch trunk configuration are not included in the supplied ACL text and must be documented from the actual lab configuration, not guessed.

## Suggested test matrix
| Source | Destination / test | Expected result |
|---|---|---|
| Guest VLAN 30 | `192.168.20.10` TCP/80 | Permit |
| Guest VLAN 30 | `192.168.20.10` TCP/443 | Permit |
| Guest VLAN 30 | Other routed IP destination | Deny |
| Admin VLAN 20 | VLAN 10 subnet | Deny |
| Admin VLAN 20 | VLAN 30 subnet | Deny |
| Admin VLAN 20 | Other routed destination | Permit, subject to routing and other controls |
| IT VLAN 10 | Routed destination | No ACL filtering from this exercise |

A Guest ping to the web server is expected to fail under this policy because ICMP is not permitted. Use an HTTP/HTTPS client test for the allowed services.

## Evidence to add
Capture the actual EVE-NG device configurations and test results:
- `show vlan brief` (switch, if supported)
- `show interfaces trunk` (switch, if supported)
- `show ip interface brief` (router)
- `show ip interface <actual-subinterface>`
- `show access-lists`
- Browser or HTTP client result for Guest-to-web-server TCP/80 and TCP/443
- Denied traffic test results and ACL counters

## Accuracy note
This package documents the topology and ACL policy supplied for the lab. It does not claim that the complete lab has been configured or tested. Add actual device configurations and screenshots after verifying them in EVE-NG.
