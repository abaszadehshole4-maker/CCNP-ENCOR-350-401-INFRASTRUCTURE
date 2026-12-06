# Troubleshooting Checklist

| Symptom | Check |
|---|---|
| Underlay ping fails | Interface state, addressing, subnet mask, cabling |
| IKEv2 SA absent | Peer IP, PSK, proposal, policy, identity match |
| IKEv2 READY but no IPsec packets | Generate traffic; inspect tunnel source/destination and IPsec profile |
| IPsec counters increase but Tunnel0 is down | Tunnel source/destination, tunnel IPs and interface state |
| Tunnel0 up but OSPF not FULL | OSPF process, area, network type, hello/dead timers, ACLs |
| OSPF FULL but remote LAN unavailable | Learned routes, LAN interface, host gateway, ACL and return path |

Useful commands:

```cisco
show ip interface brief
show crypto ikev2 sa
show crypto ipsec sa
show interface Tunnel0
show ip ospf neighbor
show ip route
show ip route ospf
show running-config interface Tunnel0
```

## Security notes
- Replace the example PSK with a unique lab secret on both routers.
- Never commit actual credentials, PSKs, private keys or confidential configs to a public repository.
- Apply changes only to equipment and labs you are authorized to administer.
- CLI syntax and algorithm support vary by IOS/IOS XE platform and image.
