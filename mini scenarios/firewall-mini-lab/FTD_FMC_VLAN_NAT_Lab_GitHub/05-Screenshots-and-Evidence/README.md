# Screenshots and evidence

Place screenshots captured from the user's live FMC/EVE-NG lab in this folder. Screenshots were not embedded in this initial package; add your own images after checking for passwords, tokens, public management details, or other sensitive values.

Suggested filenames:

1. `01-ftd-interface-parent-and-subinterfaces.png`
2. `02-security-zone-membership.png`
3. `03-network-objects.png`
4. `04-corporate-acp-rule.png`
5. `05-corporate-manual-dynamic-pat.png`
6. `06-guest-manual-dynamic-pat.png`
7. `07-server-manual-dynamic-pat.png`
8. `08-ftd-default-route.png`
9. `09-corporate-ping-and-xlate.png`
10. `10-guest-test-results.png`

## Evidence log template

| Date | VLAN | Endpoint IP | Target IP | Gateway ping | Target ping | NAT entry seen | Notes |
|---|---|---|---|---|---|---|---|
| | Corporate | | Verified R6 Loopback0 | | | | User reports path works; fill exact output |
| | Guest | `10.20.20.10` (test host) | Verified R6 Loopback0 | Success to `10.20.20.1` | Failed at last test | Not confirmed | Continue troubleshooting routing/ACP/NAT evidence |
| | Server | Verify | Verified R6 Loopback0 | | | | Not tested/confirmed |
