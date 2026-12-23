# 6. Verification test procedure

## PC01 adapter plan

| Adapter | Address | Gateway | Role |
|---|---|---|---|
| Ethernet0 | `192.168.110.139/24` | `192.168.110.2` | Original VMnet8 adapter; preserve |
| Ethernet1 | `192.168.129.10/24` | `192.168.129.254` | FortiGate LAN test adapter |

For a controlled path through FortiGate, Ethernet0 should be disabled temporarily and Ethernet1 should be active. Re-enable Ethernet0 after the test if required. Avoid competing default gateways.

## Baseline tests already reported

### LAN gateway

PC01 successfully pinged FortiGate port2 at `192.168.129.254`.

### Public IP connectivity

The reported test:

```cmd
ping 1.1.1.1
```

Result: 4 sent, 4 received, 0% loss; minimum 46 ms, maximum 128 ms, average 80 ms.

The FortiGate session-table output also contained a session for source `192.168.129.10` with SNAT to `192.168.110.143`, providing additional evidence that PC01 traffic passed through FortiGate.

### DNS lookup

The reported test:

```cmd
nslookup example.com
```

The resolver was shown as `1.1.1.1`. The first request timed out after two seconds, but a subsequent response returned two IPv6 and two IPv4 addresses. Conclusion: DNS eventually resolved successfully, but the initial timeout should be noted if it repeats.

## HTTP deny test – already verified

From PC01:

```powershell
curl.exe -I --connect-timeout 5 --max-time 10 http://example.com
```

Two FortiGate memory-log records were supplied. Both showed:

- `srcip=192.168.129.10`
- `srcintf="port2"`
- `dstintf="port1"`
- `dstport=80`
- `proto=6` (TCP)
- `action="deny"`
- `policyid=2`
- `policyname="BLOCK-PC01-HTTP"`
- `service="HTTP"`
- `trandisp="noop"`
- `sentbyte=0`, `rcvdbyte=0`, `sentpkt=0`, `rcvdpkt=0`

This proves that the specific HTTP deny policy matched and denied PC01's HTTP attempts. `trandisp="noop"` is consistent with no NAT being applied to the denied traffic.

## HTTPS allow test – follow-up still required

Run from PC01:

```powershell
curl.exe -I --connect-timeout 5 --max-time 15 https://example.com
```

A successful HTTP response (for example 200, 301, or another valid response) indicates that the TLS/HTTP connection reached the destination. Then retrieve the corresponding FortiGate log and look for:

- `srcip=192.168.129.10`
- `dstport=443`
- `action="accept"`
- `policyid=1`
- `policyname="LAN-to-WAN"`

The supplied conversation did not include this HTTPS command's result or its accept log. Do not mark the HTTPS test completed until it is captured.

## Retrieve memory traffic logs through CLI

Commands used:

```fortios
execute log filter device 0
execute log filter category 0
execute log filter field srcip 192.168.129.10
execute log filter view-lines 20
execute log display
```

`device 0` selects memory logging; `category 0` selects traffic logs on the tested FortiOS release.

## Session-table SNAT verification

The reported session included:

```text
hook=post dir=org act=snat
192.168.129.10:52169->2.23.231.249:80(192.168.110.143:52169)

hook=pre dir=reply act=dnat
2.23.231.249:80->192.168.110.143:52169(192.168.129.10:52169)

policy_id=1
```

Interpretation:

- Original client source: `192.168.129.10:52169`.
- Destination: `2.23.231.249:80`.
- Translated source: `192.168.110.143:52169`.
- Reply traffic was reverse-translated to the original client.
- The session was handled by policy ID 1.

This session is evidence of SNAT while policy 1 matched. Later, the specific HTTP deny policy was installed above policy 1, and new HTTP attempts generated deny logs under policy ID 2. Keep these observations separate: an earlier SNAT session under policy 1 does not mean later HTTP attempts were allowed.

Useful session commands:

```fortios
diagnose sys session filter clear
diagnose sys session filter src 192.168.129.10
diagnose sys session list
diagnose sys session filter clear
```
