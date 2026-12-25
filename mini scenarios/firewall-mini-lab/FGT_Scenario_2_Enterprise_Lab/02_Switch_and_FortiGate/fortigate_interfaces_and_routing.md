# 4. FortiGate interfaces and routing

## Observed FortiGate operating settings

The lab CLI output showed:

- Operation mode: `NAT` (NAT/Route mode)
- NGFW mode: `profile-based`
- Current virtual domain: `root`
- Maximum VDOMs: `1`
- VDOM configuration: `disable`
- HA mode: `standalone`
- Central NAT: `disable`

The fact that the displayed VLAN interfaces include `set vdom "root"` is consistent with the default root context. With VDOM feature configuration disabled, no additional VDOM switching is needed for this one-VDOM lab. Do not add VDOM commands unless the device's current configuration requires them.

## Actual VLAN interface object names

The user's CLI output showed these exact object names:

| VLAN | Exact FortiGate interface name | Parent | VLAN ID | IP address |
|---|---|---|---:|---|
| 10 | `vlan10` (lowercase v) | port2 | 10 | 10.10.10.1/24 |
| 20 | `VLAN20` | port2 | 20 | 10.20.20.1/24 |
| 30 | `VLAN30` | port2 | 30 | 10.30.30.1/24 |

**Case-sensitivity lesson:** A policy command using `set srcintf "VLAN10"` failed with `node_check_object fail!` because the configured object is named `vlan10`. Always copy the exact object name from `show system interface` / `show` output.

## Verify interfaces before changing anything

```fortios
get system interface
show system interface
get router info routing-table all
```

The following is the intended port1/port2 and VLAN design. If already configured, use `show` to verify rather than pasting changes again.

```fortios
config system interface
    edit "port1"
        set mode static
        set ip 192.168.1.2 255.255.255.0
        set allowaccess ping
        set role wan
    next
    edit "port2"
        set role lan
    next
    edit "vlan10"
        set vdom "root"
        set interface "port2"
        set vlanid 10
        set ip 10.10.10.1 255.255.255.0
        set allowaccess ping
        set role lan
    next
    edit "VLAN20"
        set vdom "root"
        set interface "port2"
        set vlanid 20
        set ip 10.20.20.1 255.255.255.0
        set allowaccess ping
        set role lan
    next
    edit "VLAN30"
        set vdom "root"
        set interface "port2"
        set vlanid 30
        set ip 10.30.30.1 255.255.255.0
        set allowaccess ping
        set role lan
    next
end
```

`set allowaccess ping` allows ping to the FortiGate interface itself. It is not the same as a forwarding firewall policy that allows a PC to reach another network.

## FortiGate default route

The FGT default route points to the R6 interface on the transit segment:

```fortios
config router static
    edit 1
        set dst 0.0.0.0 0.0.0.0
        set gateway 192.168.1.1
        set device "port1"
    next
end
```

Verify it:

```fortios
get router info routing-table all
execute ping 192.168.1.1
```

The user reported that the ping from FGT to `192.168.1.1` succeeded. This confirms reachability to R6's FGT-facing interface.
