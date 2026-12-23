# 2. IP addressing plan

## VMware and WAN network

| Device/service | Interface | Address | Notes |
|---|---|---|---|
| VMware VMnet8 | NAT network | `192.168.110.0/24` | Existing network; unchanged |
| VMware NAT gateway | VMnet8 | `192.168.110.2` | Default next hop shown by FortiGate |
| Physical laptop VMnet8 adapter | VMnet8 | `192.168.110.1` | Source address seen in the HTTPS diagnostic packet capture |
| VMware DHCP server | VMnet8 | `192.168.110.254` | Reported by PC01 Ethernet0 `ipconfig /all` |
| FortiGate | port1 | `192.168.110.143/24` | DHCP client; WAN |
| PC01 | Ethernet0 | `192.168.110.139/24` | Original adapter; preserve configuration |
| PC01 Ethernet0 gateway | Ethernet0 | `192.168.110.2` | Original VMware NAT gateway |
| PC01 Ethernet0 DNS | Ethernet0 | `192.168.110.10` | Existing local DNS server; not used for this lab LAN test |

## LAN network

| Device | Interface | Address | Notes |
|---|---|---|---|
| VMware VMnet1 | Host-only | `192.168.129.0/24` | VMware DHCP disabled |
| FortiGate | port2 | `192.168.129.254/24` | Static LAN gateway |
| PC01 | Ethernet1 | `192.168.129.10/24` | Static lab LAN address |
| PC01 Ethernet1 gateway | Ethernet1 | `192.168.129.254` | FortiGate port2 |
| PC01 Ethernet1 DNS | Ethernet1 | `1.1.1.1` | Public resolver used in the test plan |

## Upstream route observed on FortiGate

```text
S* 0.0.0.0/0 [5/0] via 192.168.110.2, port1
C  192.168.110.0/24 is directly connected, port1
C  192.168.129.0/24 is directly connected, port2
```

`S*` is the candidate default route. Although it is displayed as a static route in the routing table, it was learned/installed from the DHCP-provided gateway on port1; it was not manually added in this lab. `C` indicates a directly connected network.

## Windows Client dual-adapter note

The Windows Client has two separate adapters:

- Ethernet0: original VMnet8 adapter, `192.168.110.139/24`.
- Ethernet1: new VMnet1 lab adapter, `192.168.129.10/24`.

During controlled tests, Ethernet0 should be temporarily disabled so that the test traffic uses Ethernet1 and the FortiGate default gateway. Re-enable Ethernet0 after the test if needed. Avoid configuring two competing default gateways on the same Windows client.
