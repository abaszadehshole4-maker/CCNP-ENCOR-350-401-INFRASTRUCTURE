# Scenario objectives and roles

## Scenario name
Cisco Network Device Administration – Centralized AAA with Windows NPS (RADIUS)

## What this lab demonstrates

A domain user administers a Cisco switch over SSH. The switch delegates login authentication to Windows Server 2022 NPS using RADIUS. NPS uses Active Directory user/group information and a Network Policy to decide whether to accept or reject the request.

## Roles – do not confuse them

| Component | Role | Explanation |
|---|---|---|
| PC01 / Sara | SSH administration client | Starts an SSH connection to SW1. PC01 is not the RADIUS client. |
| SW1 | SSH server and RADIUS client (NAS) | Prompts for the login and sends the authentication request to NPS. |
| DC01 / NPS | RADIUS server | Checks the RADIUS client, shared secret, network policy, and AD identity. |
| Active Directory | Identity store | Holds Sara and the `GG_Network_Admins` security group. |

## Protocols and ports

| Leg | Protocol | Transport / port | Purpose |
|---|---|---|---|
| PC01 to SW1 | SSH | TCP 22 | Encrypted remote CLI administration |
| SW1 to DC01 | RADIUS authentication | UDP 1812 | Login authentication request / response |
| SW1 to DC01 | RADIUS accounting | UDP 1813 | Optional accounting records |
| SW1 to DC01 | ICMP | N/A | Basic reachability test only; not authentication |

This is **SSH + RADIUS for network-device administration**. It is not IEEE 802.1X. There is no 802.1X supplicant in this scenario, and no second subnet is required.

## Learning objectives

1. Understand AAA: authentication, authorization, and accounting.
2. Distinguish SSH client, SSH server, RADIUS client/NAS, RADIUS server, and AD identity store.
3. Register a Cisco switch as a RADIUS client in NPS.
4. Configure an NPS Network Policy that permits an AD security group.
5. Configure a named Cisco AAA login method list using RADIUS with local fallback.
6. Authenticate to SW1 using a domain account over SSH.
7. Test a failed RADIUS connection and local break-glass fallback.
8. Review NPS events and Cisco RADIUS statistics.
9. Add accounting after basic authentication works.

## Expected learning outcomes

- With a matching enabled NPS policy, a member of `CORP\GG_Network_Admins` should be accepted.
- A user outside the allowed group or a denied request should not be granted access.
- If NPS is unavailable and the RADIUS method returns an error/timeout, Cisco IOS may proceed to the local method configured after RADIUS.
- A RADIUS Access-Reject is a denial, not a server-unavailable condition; do not assume local fallback will override an explicit rejection.

## Scope and limitations

This initial lab tests login authentication. It does not automatically provide per-command TACACS+-style authorization. RADIUS authorization/accounting capabilities and Cisco VSA support vary by IOS image and NPS policy. Treat those as later exercises after login authentication is proven.
