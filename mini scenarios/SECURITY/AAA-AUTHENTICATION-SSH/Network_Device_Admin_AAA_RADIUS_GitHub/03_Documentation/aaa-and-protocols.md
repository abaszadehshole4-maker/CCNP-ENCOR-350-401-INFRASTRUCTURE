# AAA and protocol quick reference

## AAA components

- **Authentication:** Who is the administrator? NPS checks the credentials.
- **Authorization:** What access or privilege is granted? In this starter lab, access is controlled primarily by NPS policy and the user's AD group. Per-command authorization is a later platform-specific extension.
- **Accounting:** What session activity is recorded? Add RADIUS accounting after authentication works and verify that NPS receives the records.

## Protocol roles

| Protocol | Use in this project |
|---|---|
| SSH | PC01 securely accesses SW1 CLI over TCP 22 |
| RADIUS | SW1 sends login authentication to NPS over UDP 1812; optional accounting uses UDP 1813 |
| LDAP / AD DS | NPS uses domain identity and group information; LDAP is not the SSH/RADIUS transport here |
| 802.1X | Not used in this scenario |
| TACACS+ | Not used in this starter lab; optional separate comparison project |

## RADIUS vs 802.1X

RADIUS is an AAA protocol. 802.1X is port-based network access control that commonly uses EAP between a supplicant and authenticator, with RADIUS between the authenticator and the authentication server. Our project is different: SSH carries the administrator's session to SW1, and RADIUS carries the switch's login authentication request to NPS.
