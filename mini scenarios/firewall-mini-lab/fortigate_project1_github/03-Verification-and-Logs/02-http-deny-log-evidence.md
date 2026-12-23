# 7. HTTP deny log evidence

Two log entries were provided from FortiGate memory logging. The essential fields are summarized below (UUIDs, eventtime and other long metadata are omitted here for readability).

## Record 1

```text
type="traffic" subtype="forward" level="notice"
srcip=192.168.129.10 srcport=62281 srcintf="port2"
dstip=199.232.214.172 dstport=80 dstintf="port1"
proto=6 action="deny" policyid=2
policyname="BLOCK-PC01-HTTP" service="HTTP"
trandisp="noop" sentbyte=0 rcvdbyte=0 sentpkt=0 rcvdpkt=0
```

## Record 2

```text
type="traffic" subtype="forward" level="notice"
srcip=192.168.129.10 srcport=62280 srcintf="port2"
dstip=2.23.231.249 dstport=80 dstintf="port1"
proto=6 action="deny" policyid=2
policyname="BLOCK-PC01-HTTP" service="HTTP"
trandisp="noop" sentbyte=0 rcvdbyte=0 sentpkt=0 rcvdpkt=0
```

## Interpretation

| Field | Value | Meaning |
|---|---|---|
| `srcip` | 192.168.129.10 | PC01 Ethernet1 |
| `srcintf` | port2 | LAN ingress |
| `dstintf` | port1 | Intended outgoing interface |
| `dstport` | 80 | HTTP service |
| `proto` | 6 | TCP |
| `action` | deny | Firewall denied the traffic |
| `policyid` | 2 | Matching policy ID |
| `policyname` | BLOCK-PC01-HTTP | Named deny rule |
| `trandisp` | noop | No NAT translation performed |
| bytes/packets | zero | No payload packets were forwarded in these records |

The `dstintf="port1"` field identifies the intended egress interface from the policy lookup. It does not mean the denied traffic was forwarded. The `action="deny"` and zero byte/packet counters show that the matching traffic was blocked.
