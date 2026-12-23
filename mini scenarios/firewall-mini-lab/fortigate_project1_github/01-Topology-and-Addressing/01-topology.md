# 1. Topology

## Logical topology

```text
                         INTERNET
                            |
                    VMware NAT service
                    Gateway 192.168.110.2
                            |
              VMware Workstation VMnet8 (NAT)
                       192.168.110.0/24
                            |
                         EVE Cloud0
                            |
                 FortiGate port1 (WAN)
                  192.168.110.143/24
                  DHCP client from VMnet8
                            |
                     [ FortiGate VM ]
                NAT/Route mode, FortiOS 7.0.15
                            |
                 FortiGate port2 (LAN)
                  192.168.129.254/24
                            |
                         EVE Cloud1
                            |
              VMware Workstation VMnet1 (Host-only)
                       192.168.129.0/24
                   VMware DHCP disabled
                            |
              Windows Client PC01 - Ethernet1
                    192.168.129.10/24
                    Gateway 192.168.129.254
```

## EVE-NG / VMware connections

| Component | Connection | Purpose |
|---|---|---|
| EVE-NG VM Network Adapter 1 | NAT / VMnet8 | EVE management/upstream network |
| EVE-NG VM Network Adapter 2 | Custom / VMnet1 | Exposes VMnet1 to EVE Cloud1 |
| EVE Cloud0 | FortiGate port1 | WAN side |
| EVE Cloud1 | FortiGate port2 | LAN side |
| Windows Client VM Network Adapter 1 | NAT / VMnet8 | Existing adapter, preserve |
| Windows Client VM Network Adapter 2 | Custom / VMnet1 | Lab LAN adapter |

## Design notes

- Cloud0 and Cloud1 are EVE bridge objects. They do not themselves act as DHCP servers or NAT gateways.
- VMware VMnet8 provides the existing NAT/upstream network and DHCP service.
- VMware VMnet1 is Host-only and its VMware DHCP service is disabled. PC01's Ethernet1 therefore uses a manually assigned IPv4 address.
- PC01's original Ethernet0 configuration remains on VMnet8. For a clean test through FortiGate, Ethernet0 was intended to be disabled temporarily so that Windows would not use its old default route directly.
- FortiGate port1 uses DHCP. The default route was learned automatically from the upstream DHCP information and appeared as an `S*` route in the FortiGate routing table.
- FortiGate port2 is the LAN gateway.

## Screenshot placeholders

Add your own screenshots to `05-Screenshots`:

- EVE topology showing Cloud0/Cloud1 and FortiGate interfaces.
- VMware Virtual Network Editor showing VMnet8 and VMnet1.
- Windows Client Network Connections showing Ethernet0 and Ethernet1.
