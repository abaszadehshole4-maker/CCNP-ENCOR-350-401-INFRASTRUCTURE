# 5. FortiGate firewall policies and policy NAT

## NAT design selected for this lab

The full system settings output confirmed:

```fortios
set opmode nat
set ngfw-mode profile-based
set central-nat disable
```

Because Central NAT is disabled, source NAT is configured in each outbound firewall policy with `set nat enable`. If Central NAT were enabled, a separate Central SNAT table would be used instead.

The firewall policy table was initially empty (`show firewall policy` displayed `config firewall policy` followed by `end`). The examples below use policy IDs 100–103; check that those IDs remain available before creating or replacing entries.

## Policy 100 – Employees to Internet

The exact source interface object is lowercase `vlan10`.

```fortios
config firewall policy
    edit 100
        set name "VLAN10_TO_INTERNET"
        set srcintf "vlan10"
        set dstintf "port1"
        set srcaddr "all"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set nat enable
        set logtraffic all
    next
end
```

## Policy 101 – Servers network to Internet

```fortios
config firewall policy
    edit 101
        set name "VLAN20_TO_INTERNET"
        set srcintf "VLAN20"
        set dstintf "port1"
        set srcaddr "all"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set nat enable
        set logtraffic all
    next
end
```

## Policy 102 – IT Admin to Internet

```fortios
config firewall policy
    edit 102
        set name "VLAN30_TO_INTERNET"
        set srcintf "VLAN30"
        set dstintf "port1"
        set srcaddr "all"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set nat enable
        set logtraffic all
    next
end
```

## Policy 103 – Permit employee-initiated ping to server VLAN

```fortios
config firewall policy
    edit 103
        set name "EMPLOYEES_TO_SERVERS_PING"
        set srcintf "vlan10"
        set dstintf "VLAN20"
        set srcaddr "all"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "PING"
        set nat disable
        set logtraffic all
    next
end
```

This policy allows a ping initiated from VLAN 10 to VLAN 20. FortiGate is stateful, so reply packets for that established session are permitted. It does not create a general VLAN20-to-VLAN10 initiation rule. NAT is disabled for this internal routed traffic, so the server-side VPC sees the original client source address `10.10.10.10`.

## Verify the policies

```fortios
show firewall policy
```

For this learning lab, `service ALL` and `srcaddr/dstaddr all` make the outbound policies broad. In a production environment, limit services, destinations, and sources to the minimum required. These rules are for an isolated practice topology only.
