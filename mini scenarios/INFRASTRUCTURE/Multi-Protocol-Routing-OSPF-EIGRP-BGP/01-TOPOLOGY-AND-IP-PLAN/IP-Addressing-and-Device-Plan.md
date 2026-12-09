# IP Addressing and Device Plan

## 1. Addressing table

The R2/R3/R7/R8 entries below are based on the outputs shared during the existing BGP exercise. The R1/R5/R4 entries are a **proposed integration extension** and must be checked against the actual EVE-NG topology before use.

| Device | Interface | Address / mask | Connected to | Status |
|---|---|---|---|---|
| R1 | E0/0 | 10.0.12.1/30 | R2 E0/0 | Proposed peer address; R2 is confirmed as .2 |
| R1 | E0/1 | 10.0.15.1/30 | R5 E0/0 | Proposed new Area 10 link |
| R5 | E0/0 | 10.0.15.2/30 | R1 E0/1 | Proposed new Area 10 link |
| R5 | E0/1 | 192.168.10.1/24 | VPC-OSPF | Proposed OSPF user LAN |
| R2 | E0/0 | 10.0.12.2/30 | R1 E0/0 | Confirmed from R2 output |
| R2 | E0/1 | 10.0.23.1/30 | R3 E0/0 | Confirmed from R2 output |
| R2 | E0/2 | 10.0.27.1/30 | R7 E0/0 | Confirmed from R2 output |
| R2 | Loopback0 | 192.168.2.2/32 | Local | Confirmed from R2 output |
| R3 | E0/0 | 10.0.23.2/30 | R2 E0/1 | Confirmed from R3 output |
| R3 | E0/1 | 10.0.34.1/30 | R4 E0/0 | Confirmed from R3 output |
| R3 | E0/2 | 10.0.38.1/30 | R8 E0/0 | Confirmed from R3 output |
| R3 | Loopback0 | 192.168.3.3/32 | Local | Confirmed from BGP table |
| R4 | E0/0 | 10.0.34.2/30 | R3 E0/1 | Proposed peer address; R3 is confirmed as .1 |
| R4 | E0/1 | 192.168.40.1/24 | VPC-EIGRP | Proposed EIGRP user LAN |
| R7 | E0/0 | 10.0.27.2/30 | R2 E0/2 | Confirmed from R7 output |
| R7 | Loopback0 | 203.0.113.1/24 | Local | Confirmed from R7 output |
| R8 | E0/0 | 10.0.38.2/30 | R3 E0/2 | Confirmed from R8 output |
| R8 | Loopback0 | 198.51.100.1/24 | Local | Confirmed from R8 output |
| VPC-OSPF | NIC | 192.168.10.10/24, GW 192.168.10.1 | R5 E0/1 | Proposed host setting |
| VPC-EIGRP | NIC | 192.168.40.10/24, GW 192.168.40.1 | R4 E0/1 | Proposed host setting |

## 2. Protocol and process plan

| Protocol | Process / AS | Routers | Networks |
|---|---|---|---|
| OSPF | Process 10, Area 0 | R1, R2 | 10.0.12.0/30 |
| OSPF | Process 10, Area 10 | R1, R5 | 10.0.15.0/30, 192.168.10.0/24 |
| EIGRP | AS 100 | R3, R4 | 10.0.34.0/30, 192.168.40.0/24 |
| iBGP | AS 65001 | R2, R3 | Neighbor link 10.0.23.0/30 |
| eBGP | AS 65010 ↔ AS 65001 | R7, R2 | 10.0.27.0/30 |
| eBGP | AS 65020 ↔ AS 65001 | R8, R3 | 10.0.38.0/30 |

## 3. VPC configuration

On VPC-OSPF (VPCS):

```text
ip 192.168.10.10/24 192.168.10.1
save
show ip
```

On VPC-EIGRP (VPCS):

```text
ip 192.168.40.10/24 192.168.40.1
save
show ip
```

First ping each local default gateway. Do not begin remote testing until the local gateway ping succeeds.

## 4. Interface validation is mandatory

The R2/R3 interface mappings are known from the previous command outputs. The R1/R4/R5 mappings are a design proposal. Before configuration, run on each of those routers:

```cisco
show ip interface brief
show cdp neighbors detail
show running-config | section interface
```

If the physical ports differ, replace the interface names in the configuration files. If R1/R4/R5 already have addresses or are used by another lab, stop and reconcile the addressing plan before applying changes.

## 5. Links that must not be confused

- R2–R3 (`10.0.23.0/30`) is the iBGP link, not an OSPF/EIGRP adjacency.
- R2–R7 (`10.0.27.0/30`) is eBGP.
- R3–R8 (`10.0.38.0/30`) is eBGP.
- R1–R2 (`10.0.12.0/30`) is OSPF Area 0.
- R1–R5 (`10.0.15.0/30`) is OSPF Area 10.
- R3–R4 (`10.0.34.0/30`) is EIGRP AS 100.
