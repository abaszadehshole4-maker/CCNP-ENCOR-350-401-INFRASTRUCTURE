# 3. FortiGate interfaces and routing

**Appliance:** FortiGate-VM64-KVM  
**FortiOS:** v7.0.15 build 0632  
**Mode:** NAT/Route  
**VDOM:** root  
**CPU/RAM:** 1 vCPU / 2048 MB RAM (RAM increased to 2048 MB during the lab)

## WAN – port1

Observed configuration:

```fortios
config system interface
    edit "port1"
        set vdom "root"
        set mode dhcp
        set allowaccess ping https
        set type physical
        set snmp-index 1
    next
end
```

Observed address: `192.168.110.143/24`.

The DHCP lease from VMware VMnet8 supplied the WAN addressing. The default gateway `192.168.110.2` appeared in the routing table. The user did not manually configure that default route.

## LAN – port2

Configured in the lab:

```fortios
config system interface
    edit "port2"
        set mode static
        set ip 192.168.129.254 255.255.255.0
        set allowaccess ping
        set alias "FGT-LAN"
        set status up
    next
end
```

Verification:

```fortios
show system interface port2
diagnose ip address list
```

PC01 successfully pinged `192.168.129.254`.

## Routing verification

Command:

```fortios
get router info routing-table all
```

Observed:

```text
S*      0.0.0.0/0 [5/0] via 192.168.110.2, port1, [1/0]
C       192.168.110.0/24 is directly connected, port1
C       192.168.129.0/24 is directly connected, port2
```

Interpretation:

- Default route: traffic for non-connected destinations uses `192.168.110.2` via port1.
- Connected WAN route: `192.168.110.0/24` is directly attached to port1.
- Connected LAN route: `192.168.129.0/24` is directly attached to port2.

No additional static route was required for either directly connected subnet.
