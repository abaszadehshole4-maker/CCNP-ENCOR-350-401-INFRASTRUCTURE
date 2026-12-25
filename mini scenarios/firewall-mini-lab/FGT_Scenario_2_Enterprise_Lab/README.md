# FortiGate Scenario 2 – Small Enterprise Network

A practical EVE-NG lab extending the first FortiGate exercise. The goal is to learn VLAN separation, 802.1Q trunking, FortiGate VLAN interfaces, routing, policy-based source NAT, double NAT, DNS, inter-VLAN policy control, and CLI traffic logging without adding unnecessary Windows servers or clients.

> **Lab note:** This project documents the topology and commands discussed in the lab. Interface names and some command results are based on the user's actual CLI output. Items marked **verify** should be checked against the live EVE-NG lab before reapplying a configuration.

## Learning objectives

1. Separate departments with VLANs.
2. Carry several VLANs over one 802.1Q trunk.
3. Use FortiGate VLAN subinterfaces as default gateways.
4. Route between VLANs only when firewall policy permits it.
5. Install and verify a default route toward the ISP router.
6. Understand policy-based NAT on FortiGate and a second NAT on the ISP router.
7. Verify traffic with ping, DNS lookup, traffic logs, packet sniffing, and routing/NAT tables.

## Topology

```text
                  VMware VMnet8 / Cloud0
                    192.168.110.0/24
                          |
                R6 Ethernet0/0 (DHCP)
                  192.168.110.142
                  Default via .110.2
                          |
                R6 Ethernet0/1
                   192.168.1.1/24
                          |
                FGT1 port1 (WAN)
                   192.168.1.2/24
                FGT1 port2 (802.1Q trunk)
                          |
                     SW1 (L2)
             _____________|_____________
            |             |             |
        VLAN 10        VLAN 20        VLAN 30
      Employees        Servers        IT Admin
       VPC1/VPC2         VPC3           VPC4
```

Optional management path (separate from data traffic): Cloud1 / VMware VMnet1, subnet `192.168.129.0/24`, connected to the dedicated FGT management interface. The management address used in the earlier lab was discussed as `192.168.129.10`; **verify the actual current management IP before using it**. Cloud0 is the R6 upstream connection in this scenario, not the FGT management connection.

## Addressing plan

| Device | Interface | Address | Purpose |
|---|---|---:|---|
| VMware VMnet8 gateway | VMnet8 NAT | 192.168.110.2 | Upstream gateway |
| R6 | E0/0 | 192.168.110.142/24 (DHCP, current reported lease) | Cloud0 / VMnet8 |
| R6 | E0/1 | 192.168.1.1/24 | Link to FGT WAN |
| FGT1 | port1 | 192.168.1.2/24 | WAN |
| FGT1 | port2 | no IP | VLAN trunk parent |
| FGT1 | vlan10 | 10.10.10.1/24 | Employee gateway |
| FGT1 | VLAN20 | 10.20.20.1/24 | Server-network gateway |
| FGT1 | VLAN30 | 10.30.30.1/24 | IT gateway |
| VPC1 | NIC | 10.10.10.10/24, GW 10.10.10.1 | Employee 1 |
| VPC2 | NIC | 10.10.10.11/24, GW 10.10.10.1 | Employee 2 |
| VPC3 | NIC | 10.20.20.10/24, GW 10.20.20.1 | Server-network test endpoint |
| VPC4 | NIC | 10.30.30.10/24, GW 10.30.30.1 | IT Admin |

**Important:** VPC3 only represents a host on the server subnet. It is not a real Windows/Linux server and does not provide DNS, HTTP, Active Directory, or other application services.

## Five-folder structure

- `01_Topology_and_IP_Plan/` – topology, interface links, and address plan.
- `02_Switch_and_FortiGate/` – switch reference, FortiGate interfaces, routes, and firewall policies.
- `03_ISP_Router_and_NAT/` – R6 WAN setup, default route, and second NAT stage.
- `04_Verification_Logs_and_Troubleshooting/` – ping/DNS tests, NAT checks, CLI logs, sniffer, and troubleshooting.
- `05_Documentation_and_Screenshots/` – screenshot guide and evidence folder.

## Recommended operating sequence

1. Confirm EVE-NG cabling and Cloud0 mapping.
2. Confirm SW1 VLANs, access ports, and trunk (already reported complete in the lab).
3. Verify FGT interfaces and the connected/static routes.
4. Verify the four firewall policies.
5. Verify R6 DHCP/default-route status and its NAT configuration.
6. Test from VPC1, then test same-VLAN and inter-VLAN traffic.
7. Inspect traffic logs and use a short packet capture.
8. Add screenshots to `05_Documentation_and_Screenshots/screenshots/`.

## Important configuration facts from this lab

- FGT operation mode: NAT/Route.
- NGFW mode: profile-based.
- VDOM feature: disabled; the single default context is `root`.
- Central NAT: disabled. Therefore, this lab uses `set nat enable` within each outbound firewall policy.
- Exact interface object names matter: the actual VLAN 10 interface is **`vlan10` (lowercase v)**, while the other two are **`VLAN20`** and **`VLAN30`**. FortiGate rejected `VLAN10` because that exact object name did not exist.
- R6 E0/0 was reported as DHCP `192.168.110.142/24`, with default route `S* 0.0.0.0/0 via 192.168.110.2`.
- Confirmed tests: FGT could ping R6 at `192.168.1.1`; VPC1 could ping VMware VMnet8 gateway `192.168.110.2`.
- The user reported continuing through the later external-IP/NAT checks, but the raw output was not supplied in the conversation. Record exact evidence/screenshots before claiming those checks passed.

## Safety and change-control notes

- These are lab examples, not production-ready security rules. `service ALL` and broad address objects are intentionally permissive for learning; do not copy them into a production firewall without narrowing the services, destinations, and source networks.
- Before creating policies, verify the policy IDs are unused with `show firewall policy`.
- Before configuring R6 NAT, inspect existing NAT configuration to avoid replacing or duplicating rules.
- Do not change the working Cloud0 / VMnet8 connection or existing Cloud1 management setup just to match an example diagram.
- Do not assume the DHCP lease on R6 E0/0 will always remain `.142`; verify it with `show ip interface brief`.

## Screenshot suggestions

See `05_Documentation_and_Screenshots/SCREENSHOT_CHECKLIST.md` for suggested evidence and filenames.
