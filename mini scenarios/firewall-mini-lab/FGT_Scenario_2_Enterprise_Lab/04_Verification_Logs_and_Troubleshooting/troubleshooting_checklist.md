# 9. Troubleshooting checklist

## If VLAN 10 cannot ping its FortiGate gateway

- Confirm VPC1 address/mask/gateway with VPCS `show`.
- Confirm SW1 port toward VPC1 is access VLAN 10.
- Confirm SW1 trunk allows VLAN 10, 20, and 30.
- Confirm FGT parent is `port2` and VLAN subinterface is ID 10.
- Use the exact FGT object name `vlan10` (lowercase v).
- Check interface link state and `diagnose ip address list`.

## If FGT cannot ping R6

- Check FGT port1 is `192.168.1.2/24` and R6 E0/1 is `192.168.1.1/24`.
- Check both interfaces are up.
- Check R6 E0/1 is connected to FGT port1, not Cloud0.
- Test each direction from the directly connected peer.

## If VPC1 cannot ping the server-network VPC3

- Confirm VPC3 is in VLAN 20 with address `10.20.20.10/24` and gateway `10.20.20.1`.
- Confirm FGT VLAN20 interface name is exactly `VLAN20`.
- Confirm policy 103 uses `srcintf "vlan10"` and `dstintf "VLAN20"`.
- Confirm policy 103 has `service "PING"`, `action accept`, and `nat disable`.
- Check policy order and ensure no earlier rule matches the traffic differently.

## If VPC1 reaches 192.168.110.2 but not an external IP

- This proves reachability to the VMnet8 gateway, not necessarily beyond it.
- Confirm FGT default route via `192.168.1.1`.
- Confirm R6 default route via `192.168.110.2`.
- Confirm FGT policy 100 allows outbound traffic and NAT is enabled.
- Confirm R6 NAT ACL matches `192.168.1.2`, E0/1 is NAT inside, and E0/0 is NAT outside.
- Check `show ip nat translations` on R6 while generating new traffic.
- Remember VMware NAT/firewall/host connectivity can also affect the upstream result.

## If DNS name ping fails

- Check VPC1 DNS value with VPCS `show` and set `ip dns 8.8.8.8` if appropriate.
- Check IP reachability to a DNS resolver first.
- DNS queries commonly use UDP 53 (and may use TCP 53); make sure the outbound rule permits DNS.
- If name resolution works but ICMP echo does not, the destination may simply not answer ping.

## If no traffic logs appear

- Check policy logging: `show firewall policy` and `set logtraffic all`.
- Check local memory logging status and forward-traffic filter.
- Generate a new session and allow it to close/update.
- Reset filters with `execute log filter reset all`.
- Use packet sniffer to observe packets immediately even when log storage is unavailable.
