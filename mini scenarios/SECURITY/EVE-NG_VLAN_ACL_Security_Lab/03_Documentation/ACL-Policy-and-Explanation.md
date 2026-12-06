# ACL Policy and Explanation

## 1. Guest ACL: `GUEST-IN`
The first two permit statements allow TCP traffic from `192.168.30.0/24` to the single web server `192.168.20.10` on destination ports 80 (HTTP) and 443 (HTTPS).

The final explicit deny blocks all other IPv4 traffic sourced from the Guest subnet as it enters the router from VLAN 30. The explicit deny makes the policy visible in the ACL and allows its matches to be counted. An ACL also has an implicit deny at the end.

## 2. Admin ACL: `ADMIN-IN`
The first deny blocks Admin-subnet traffic destined for `192.168.10.0/24` (IT).
The second deny blocks Admin-subnet traffic destined for `192.168.30.0/24` (Guest).
The final permit allows other IPv4 destinations, subject to routing and any other security controls.

## 3. Direction: inbound
Applying an ACL `in` on a VLAN subinterface means the router evaluates packets as they enter that subinterface from that VLAN.

An interface can have one IPv4 ACL per direction. If another inbound policy is already attached, combine the required entries into one ACL rather than attaching a second inbound ACL.

## 4. Same-VLAN limitation
The Admin PC and web server are both shown in VLAN 20. Their same-subnet traffic is switched locally and does not pass through R1. Therefore, the router ACL described here does not control Admin-PC-to-server traffic within VLAN 20.

## 5. Testing
A Guest ping to the web server should fail under this policy because only TCP ports 80 and 443 are permitted. Test the allowed services with a browser or TCP/HTTP client instead.

If HTTP/HTTPS fails, check:
- Web server address and default gateway
- Whether the web service is listening on TCP 80/443
- VLAN access-port assignment
- Switch trunk and router subinterface configuration
- Routing and ACL hit counters

Do not change ACL entries until these dependencies have been checked.
