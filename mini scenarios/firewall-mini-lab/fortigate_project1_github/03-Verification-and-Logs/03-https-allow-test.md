# 8. Follow-up: verify HTTPS is allowed

The lab design expects PC01's HTTP traffic to be denied by policy 2 and its HTTPS traffic to be allowed by policy 1. The HTTP deny logs have been captured; the HTTPS allow result has not yet been supplied.

## Test from PC01 PowerShell

```powershell
curl.exe -I --connect-timeout 5 --max-time 15 https://example.com
```

Expected: a valid HTTP response over TLS, such as `200`, `301`, or another server response. A redirect is still evidence that the HTTPS connection was permitted.

## Retrieve the corresponding log

```fortios
execute log filter device 0
execute log filter category 0
execute log filter field srcip 192.168.129.10
execute log filter view-lines 20
execute log display
```

Look for `dstport=443`, `action="accept"`, `policyid=1`, and `policyname="LAN-to-WAN"`.

## If no accept log appears

1. Confirm the test is from PC01 Ethernet1 (`192.168.129.10`).
2. Confirm Ethernet0 (VMnet8) is disabled for this controlled test.
3. Confirm Policy 2 is above Policy 1 and its service is HTTP only.
4. Confirm Policy 1 still has service ALL, action ACCEPT, and NAT enabled.
5. Confirm memory logging is enabled and forward-traffic is enabled.
6. Check the current routing table and active session table.

Do not change the broad policy until the log has been inspected.
