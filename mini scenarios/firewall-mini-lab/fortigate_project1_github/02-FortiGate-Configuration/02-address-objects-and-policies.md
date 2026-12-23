# 4. Address objects and firewall policies

## Address objects

### LAN_NET – LAN subnet object

```fortios
config firewall address
    edit "LAN_NET"
        set subnet 192.168.129.0 255.255.255.0
        set comment "FortiGate LAN subnet"
    next
end
```

This object represents the entire `192.168.129.0/24` LAN.

### PC01_HOST – single host object

Policy 2 references `PC01_HOST`. Confirm that this object exists and represents PC01:

```fortios
config firewall address
    edit "PC01_HOST"
        set subnet 192.168.129.10 255.255.255.255
        set comment "Corporate Windows Client PC01"
    next
end
```

A `/32` mask represents one IPv4 host.

### Duplicate/legacy LAN object

A second object was also created during the lab:

`LAN_192.168.129.0 255.255.255.0`

It represents the same `192.168.129.0/24` subnet as `LAN_NET`. The active LAN-to-WAN policy was subsequently changed to use `LAN_NET`. The duplicate object was left in place; do not delete it until all references are checked.

## Policy 1 – LAN-to-WAN allow + SNAT

```fortios
config firewall policy
    edit 1
        set name "LAN-to-WAN"
        set srcintf "port2"
        set dstintf "port1"
        set action accept
        set srcaddr "LAN_NET"
        set dstaddr "all"
        set schedule "always"
        set service "ALL"
        set logtraffic all
        set nat enable
    next
end
```

Purpose: permits LAN traffic to the WAN and applies source NAT using the outgoing interface address (port1's DHCP address, `192.168.110.143`).

## Policy 2 – BLOCK-PC01-HTTP

```fortios
config firewall policy
    edit 2
        set name "BLOCK-PC01-HTTP"
        set srcintf "port2"
        set dstintf "port1"
        set srcaddr "PC01_HOST"
        set dstaddr "all"
        set schedule "always"
        set service "HTTP"
        set logtraffic all
    next
end
```

The action is DENY by default on a FortiGate IPv4 firewall policy. Therefore, the ordinary `show firewall policy` output omits `set action deny`. To display default values, use:

```fortios
show full-configuration firewall policy
```

## Policy order

Policy 2 must be above Policy 1. The move command used was:

```fortios
config firewall policy
    move 2 before 1
end
```

Expected order:

| Order | Policy ID | Policy | Result |
|---:|---:|---|---|
| 1 | 2 | BLOCK-PC01-HTTP | Deny PC01 HTTP (TCP/80) |
| 2 | 1 | LAN-to-WAN | Allow remaining matched LAN traffic; SNAT enabled |

FortiGate evaluates firewall policies from top to bottom and uses the first matching policy. The specific HTTP deny must precede the broader allow rule.

## Verification commands

```fortios
show firewall address
show firewall address LAN_NET
show firewall address PC01_HOST
show firewall policy
show full-configuration firewall policy
```

**Note:** The service group / address group exercise (Priority 3) is not part of this completed project. It is a follow-on scenario.
