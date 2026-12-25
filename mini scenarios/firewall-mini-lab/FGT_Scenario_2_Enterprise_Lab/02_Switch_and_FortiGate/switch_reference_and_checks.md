# 3. SW1 – Layer 2 switch reference

The user reported that the switch commands were already completed. Do not reapply this reference blindly. Use it to compare the intended VLAN/trunk/access-port design with the actual switch running configuration.

## Intended VLAN membership

| SW1 port role | VLAN | Connected device |
|---|---:|---|
| Trunk to FGT port2 | 10, 20, 30 tagged | FGT1 port2 |
| Access port 1 | 10 | VPC1 |
| Access port 2 | 10 | VPC2 |
| Access port 3 | 20 | VPC3 |
| Access port 4 | 30 | VPC4 |

## IOS-style reference configuration

Replace interface IDs with the actual ports used in the EVE-NG topology. Some IOL images have fixed 802.1Q encapsulation and do not accept `switchport trunk encapsulation dot1q`; omit that command if the switch rejects it.

```cisco
configure terminal
vlan 10
 name EMPLOYEES
vlan 20
 name SERVERS
vlan 30
 name IT_ADMIN
!
interface Ethernet0/0
 description TRUNK_TO_FGT_PORT2
 switchport mode trunk
 switchport trunk allowed vlan 10,20,30
 no shutdown
!
interface Ethernet0/1
 description VPC1_EMPLOYEE
 switchport mode access
 switchport access vlan 10
 spanning-tree portfast
 no shutdown
!
interface Ethernet0/2
 description VPC2_EMPLOYEE
 switchport mode access
 switchport access vlan 10
 spanning-tree portfast
 no shutdown
!
interface Ethernet0/3
 description VPC3_SERVER_NET_TEST
 switchport mode access
 switchport access vlan 20
 spanning-tree portfast
 no shutdown
!
interface Ethernet1/0
 description VPC4_IT_ADMIN
 switchport mode access
 switchport access vlan 30
 spanning-tree portfast
 no shutdown
end
write memory
```

## Verification commands

```cisco
show vlan brief
show interfaces trunk
show interfaces status
show running-config
```

Expected checks:

- VLANs 10, 20, and 30 exist and are active.
- The FGT-facing port is trunking and allows VLANs 10, 20, and 30.
- Each VPC-facing port is an access port in the correct VLAN.
