# 9. Troubleshooting notes and concepts

## DHCP and APIPA on VMnet1

VMnet1 was confirmed as Host-only, subnet `192.168.129.0/24`, with VMware DHCP disabled. Therefore, PC01 Ethernet1 initially received an APIPA address when no DHCP server was available. A static address was then configured: `192.168.129.10/24`, gateway `192.168.129.254`.

## Why the VMware gateway appeared automatically

FortiGate port1 was configured as a DHCP client (`set mode dhcp`). The default route via `192.168.110.2` appeared in the routing table without a manually configured static default route. The route was installed from DHCP-provided gateway information. The connected route to `192.168.110.0/24` appeared because port1 had an address in that subnet.

## Why DNS was not manually configured on FortiGate WAN

The WAN port uses DHCP. Upstream DHCP can supply DNS information as well as an address and gateway, depending on DHCP settings and FortiOS interface behavior. The exact DNS server currently used by FortiGate was not confirmed in the captured results. PC01 Ethernet1 was configured with public DNS `1.1.1.1` for the lab tests.

## Why `show firewall policy` did not show `set action deny`

DENY is the default action for an IPv4 firewall policy. The regular `show` command may omit default-valued settings. Use:

```fortios
show full-configuration firewall policy
```

to inspect default values as well.

## Why address objects are used

`LAN_NET` represents the entire `192.168.129.0/24` subnet. `PC01_HOST` represents one host, `192.168.129.10/32`. Address objects make policies reusable and easier to maintain.

A second object named `LAN_192.168.129.0 255.255.255.0` was also created during the lab. It duplicates `LAN_NET`. The active policy references `LAN_NET`; the duplicate was not removed. Check references before deleting objects.

## Why the deny log shows `trandisp="noop"`

The HTTP session matched a deny policy. No source NAT was applied to the denied traffic. This is expected. The earlier session-table SNAT evidence was captured while policy ID 1 handled a session; after the specific HTTP deny rule was added above it, new HTTP requests matched policy ID 2 instead.

## Why ICMP and DNS tests are not enough by themselves

- Ping to `1.1.1.1` tests IP reachability using ICMP, but does not prove DNS or web browsing.
- `nslookup example.com` tests DNS. In the reported run, the initial request timed out but a later response returned A and AAAA records.
- `curl` to HTTP/HTTPS tests application connectivity and can be matched against the HTTP/HTTPS service objects.
- FortiGate session output verifies the actual policy and NAT translation applied to a flow.
- Firewall traffic logs show the policy action and relevant metadata.

## GUI troubleshooting is out of scope

The FortiGate GUI on `192.168.110.143:443` reset the TLS connection during the lab. TCP connectivity to port 443 succeeded, and FortiGate `httpsd` was running, but GUI login was not established. The user chose to stop GUI troubleshooting and continue via the EVE-NG console/CLI. This GUI issue is not required for the current CLI firewall project.
