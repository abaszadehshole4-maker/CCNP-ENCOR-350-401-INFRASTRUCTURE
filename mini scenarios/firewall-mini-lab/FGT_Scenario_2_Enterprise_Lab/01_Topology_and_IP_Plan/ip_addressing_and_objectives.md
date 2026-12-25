# 2. IP plan and learning objectives

## Addressing table

| Network | Subnet | FortiGate gateway | Endpoint(s) |
|---|---|---|---|
| Employees / VLAN 10 | 10.10.10.0/24 | 10.10.10.1 | VPC1 `.10`, VPC2 `.11` |
| Servers / VLAN 20 | 10.20.20.0/24 | 10.20.20.1 | VPC3 `.10` |
| IT Admin / VLAN 30 | 10.30.30.0/24 | 10.30.30.1 | VPC4 `.10` |
| FGT–R6 transit | 192.168.1.0/24 | FGT `.2`, R6 `.1` | Point-to-point lab segment |
| Cloud0 / VMnet8 | 192.168.110.0/24 | VMware gateway `.2` | R6 E0/0 currently `.142` by DHCP |
| Optional Cloud1 / VMnet1 | 192.168.129.0/24 | Host-only management segment | Verify FGT management IP |

## Seven core objectives

1. **VLAN separation:** Employees, Servers, and IT Admin are separate Layer 2 broadcast domains.
2. **802.1Q trunking:** One link between SW1 and FGT carries tagged VLAN 10, 20, and 30 frames.
3. **VLAN subinterfaces:** FGT creates one logical Layer 3 interface and gateway per VLAN.
4. **Inter-VLAN routing:** FGT routes between directly connected VLAN subnets, but the firewall policy determines whether the traffic is permitted.
5. **Default routing:** FGT sends non-local traffic to R6; R6 sends upstream traffic to VMware's gateway.
6. **NAT:** FGT translates internal sources to its WAN address; R6 can translate that WAN address again to its Cloud0-facing DHCP address.
7. **Verification:** Use routing tables, ping, DNS tests, NAT translations, traffic logs, and packet capture to understand packet handling.

## Why VPCs are enough

VPCs are lightweight endpoints for IP addressing, gateway, ping, and simple DNS-resolution tests. They are sufficient for this networking-focused exercise. A VPC is not a replacement for a real server when the lab later requires services such as DNS hosting, web services, Windows authentication, or Active Directory.
