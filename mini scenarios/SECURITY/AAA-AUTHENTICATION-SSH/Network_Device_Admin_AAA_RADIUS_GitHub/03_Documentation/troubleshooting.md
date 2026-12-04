# Troubleshooting guide

## 1. SW1 cannot ping DC01 (192.168.110.10)

Check:

- EVE-NG VM Network Adapter 1 is connected to VMnet8.
- The EVE lab uses Cloud0/pnet0.
- The switch port connected to Cloud0 is in VLAN 110 and is up.
- `interface Vlan110` exists, is `192.168.110.20/24`, and is up/up.
- The proposed SW1 address is not duplicated.
- PC01, DC01, and EVE's Cloud0 bridge are really in the same `192.168.110.0/24` segment.

Useful commands:

```cisco
show ip interface brief
show vlan brief
show mac address-table dynamic
ping 192.168.110.10
```

## 2. SW1 can ping DC01, but RADIUS authentication fails

Check:

- NPS has SW1 registered with the actual RADIUS packet source IP.
- `ip radius source-interface Vlan110` matches the registered address.
- Shared secret matches exactly on both sides.
- UDP 1812 is allowed through Windows Firewall.
- NPS Network Policy is enabled, grants access, and includes the user's AD group.
- The policy's authentication method matches the method used by the switch.
- NPS has been registered in AD and can query the domain.
- NPS event logs show whether the request was received and why it was accepted/rejected.

## 3. RADIUS times out

A timeout commonly points to reachability, wrong source IP/client registration, firewall, wrong shared secret, or service availability. Check `show aaa servers`, `show radius statistics`, and NPS logs.

## 4. NPS returns Access-Reject

This is different from a timeout. Check the user account, group membership, policy order, policy conditions, access permission, and authentication method. Cisco's `local` method is generally a fallback for an error/unavailable RADIUS method, not a way to override an explicit Access-Reject.

## 5. SSH does not reach SW1

Check:

- SSH is configured (`ip domain-name`, RSA keys, `ip ssh version 2`).
- VTY lines permit SSH and reference the AAA method list.
- PC01 can ping SW1.
- TCP 22 is not blocked.
- The correct switch management address is used.

## 6. Avoid lockout

Keep EVE console access open. Configure a known local break-glass account before applying the VTY method list. Do not remove local credentials until the RADIUS login has been proven and fallback has been tested.
