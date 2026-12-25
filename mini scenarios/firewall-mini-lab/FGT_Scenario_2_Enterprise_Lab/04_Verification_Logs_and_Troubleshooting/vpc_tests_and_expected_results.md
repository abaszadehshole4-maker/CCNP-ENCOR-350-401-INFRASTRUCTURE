# 7. VPC addressing and verification tests

## VPC endpoint configuration

Use the VPCS console for each endpoint. Replace values only if the existing addressing plan is different.

### VPC1 – Employee 1 (VLAN 10)

```text
ip 10.10.10.10/24 10.10.10.1
ip dns 8.8.8.8
show
save
```

### VPC2 – Employee 2 (VLAN 10)

```text
ip 10.10.10.11/24 10.10.10.1
show
save
```

### VPC3 – Server-subnet test endpoint (VLAN 20)

```text
ip 10.20.20.10/24 10.20.20.1
show
save
```

### VPC4 – IT Admin (VLAN 30)

```text
ip 10.30.30.10/24 10.30.30.1
show
save
```

VPC3 is only a network endpoint on VLAN20; it does not host actual server software.

## Test sequence

Run tests in this order to isolate faults.

| Test | Command / source | What it checks | Expected interpretation |
|---|---|---|---|
| 1 | VPC1: `ping 10.10.10.1` | VPC1 to FGT VLAN gateway | Confirms VLAN10 access, trunk tag, FGT interface reachability |
| 2 | VPC1: `ping 10.10.10.11` | Same-VLAN reachability | Confirms local switching within VLAN10 |
| 3 | VPC1: `ping 10.20.20.10` | VLAN10 to VLAN20 | Requires policy 103 and routing; NAT disabled |
| 4 | FGT: `execute ping 192.168.1.1` | FGT WAN to R6 | Confirms transit link reachability |
| 5 | VPC1: `ping 192.168.110.2` | PC1 to VMnet8 gateway | User confirmed this test succeeded; verifies path to upstream NAT gateway |
| 6 | VPC1: `ping 1.1.1.1` | External IP reachability | Tests end-to-end upstream routing/NAT; ICMP may be blocked by remote destination |
| 7 | VPC1: `ping google.com` | DNS resolution plus ping | If name resolves but ping fails, DNS may still work and ICMP may be blocked |

## DNS explanation

DNS (Domain Name System) resolves names such as `google.com` into IP addresses. DNS does not route packets or translate source addresses. Routing selects the next hop; NAT changes IP/port information at a translation boundary; DNS maps a name to records such as A (IPv4) and AAAA (IPv6).

VPC1 is configured with `8.8.8.8` as its DNS resolver in this example. DNS commonly uses UDP port 53 and may use TCP port 53. `ping google.com` is a convenient simple test in VPCS, but remember that the test combines name resolution and ICMP reachability. If the hostname is resolved to an IP but there are no echo replies, DNS may have succeeded while ICMP is blocked.

## Results already reported in this lab

- FGT ping to R6 `192.168.1.1`: succeeded.
- VPC1 ping to VMnet8 gateway `192.168.110.2`: succeeded.
- R6 E0/0: `up/up`, DHCP `192.168.110.142`; default route `S* 0.0.0.0/0 via 192.168.110.2`.
- R6 NAT and the external-IP test were subsequently described by the user as done, but the exact command output was not shared. Add the actual outputs/screenshots to this project before treating them as independently verified evidence.
- DNS and inter-VLAN test results were not provided in the conversation; record the actual outcomes in the table below.

## Fill-in test record

| Test | Result (Pass/Fail/Not run) | Observed output / notes |
|---|---|---|
| VPC1 → 10.10.10.1 |  |  |
| VPC1 → VPC2 (10.10.10.11) |  |  |
| VPC1 → VPC3 (10.20.20.10) |  |  |
| FGT → R6 (192.168.1.1) | Pass (reported) |  |
| VPC1 → VMware gateway (192.168.110.2) | Pass (reported) |  |
| VPC1 → 1.1.1.1 |  |  |
| VPC1 → google.com |  |  |
