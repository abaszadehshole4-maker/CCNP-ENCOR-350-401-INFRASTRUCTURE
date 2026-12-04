# Verification checklist – centralized AAA with Windows NPS

## Network and identity
- [ ] DC01 hostname and IP verified (`WIN-VASNOPCSMHH`, `192.168.110.10/24`).
- [ ] PC01 hostname, domain membership and current IP verified (`corp.local`; expected `192.168.110.139/24`).
- [ ] SW1 management SVI verified (`192.168.110.20/24`, VLAN 110).
- [ ] SW1 can reach DC01; PC01 can reach SW1 SSH/TCP 22.

## Windows NPS
- [x] NPAS role installed.
- [x] IAS service running.
- [x] NPS computer account listed in `RAS and IAS Servers`.
- [x] Enabled RADIUS client exists at `192.168.110.20` (friendly name `SW`).
- [ ] Shared secret rotated after transcript exposure and verified without displaying it.
- [ ] Network Policy uses a dedicated approved admin group, not an unnecessarily broad group.
- [ ] Firewall permits only the required UDP RADIUS ports from SW1 on the private lab profile.
- [ ] NPS accept event captured for the successful test.

## Cisco SW1
- [x] `aaa new-model` configured.
- [x] Named RADIUS server `DC01-NPS` configured for `192.168.110.10`.
- [x] RADIUS server group `NPS-GROUP` references `DC01-NPS`.
- [x] `ip radius source-interface Vlan110` configured.
- [x] VTY method list `SSH-LOGIN` uses `group NPS-GROUP local`.
- [x] VTY lines apply `login authentication SSH-LOGIN` and allow SSH only.
- [x] Direct `test aaa` authentication for Sara succeeded.
- [ ] `show radius statistics` captured after successful test.
- [ ] Actual SSH login from PC01 succeeded with Sara.
- [ ] Local fallback tested safely with console session retained.

## Evidence and security
- [ ] Screenshots redact passwords, shared secrets, hashes, tokens and unrelated personal data.
- [ ] No real credentials or secret values are committed to GitHub.
- [ ] Exposed lab password and RADIUS secret rotated.
- [ ] README completion status updated only after pending tests are complete.
