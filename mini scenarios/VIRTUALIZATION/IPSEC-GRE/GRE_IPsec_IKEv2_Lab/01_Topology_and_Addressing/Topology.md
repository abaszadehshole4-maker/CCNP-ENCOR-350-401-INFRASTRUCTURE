# Topology and Addressing

```text
LAN 1: 192.168.10.0/24                  LAN 2: 192.168.20.0/24
       |                                        |
R1 Ethernet0/1                            R2 Ethernet0/1
       |                                        |
R1 Ethernet0/0 ---- underlay link ---- R2 Ethernet0/0
172.16.12.1/30                         172.16.12.2/30
        \                                  /
         \----- GRE Tunnel0 (IPsec) ------/
              10.10.10.1/30
              10.10.10.2/30

                 OSPF process 10
                     area 0
```

## Interface roles
- R1 Ethernet0/1: LAN.
- R1 Ethernet0/0: underlay link to R2 Ethernet0/0.
- R2 Ethernet0/0: underlay link to R1 Ethernet0/0.
- R2 Ethernet0/1: LAN.

## Example addressing
| Router | Interface | Example address |
|---|---|---|
| R1 | Ethernet0/0 | 172.16.12.1/30 |
| R1 | Ethernet0/1 | 192.168.10.1/24 |
| R1 | Tunnel0 | 10.10.10.1/30 |
| R2 | Ethernet0/0 | 172.16.12.2/30 |
| R2 | Ethernet0/1 | 192.168.20.1/24 |
| R2 | Tunnel0 | 10.10.10.2/30 |

The underlay peer addresses were shown in the supplied crypto output. LAN and GRE interface addresses are example values from the earlier proposed plan; verify them on the routers before use.
