# Command reference

## OSPF verification
```cisco
show ip ospf neighbor
show ip ospf interface brief
show ip route ospf
show ip protocols
show ip ospf database
```

## Prefix-list verification
```cisco
show ip prefix-list
show ip prefix-list R3-OSPF-IN
show running-config | include prefix-list|distribute-list
```

## Main policy
```cisco
ip prefix-list R3-OSPF-IN seq 5 deny 10.10.10.0/24
ip prefix-list R3-OSPF-IN seq 10 permit 0.0.0.0/0 le 32
!
router ospf 10
 distribute-list prefix R3-OSPF-IN in
```

## Remove policy
```cisco
router ospf 10
 no distribute-list prefix R3-OSPF-IN in
 exit
no ip prefix-list R3-OSPF-IN
```
