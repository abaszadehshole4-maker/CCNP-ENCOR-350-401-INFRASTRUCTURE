# Evidence log – Cisco SW1 / Windows NPS RADIUS AAA

Record dates, screenshots and sanitized command output. Do not record passwords, shared secrets, password hashes, or private keys.

| Test | Expected result | Status | Evidence |
|---|---|---|---|
| DC01 domain query | `corp.local`; DC `WIN-VASNOPCSMHH` | PASS | PowerShell `Get-ADDomain` output in lab transcript |
| NPS role installation | NPAS Installed | PASS | `Get-WindowsFeature NPAS*` |
| NPS service | IAS Running | PASS | `Get-Service IAS` |
| AD NPS group membership | `WIN-VASNOPCSMHH$` in `RAS and IAS Servers` | PASS | `Get-ADGroupMember` output |
| NPS RADIUS client | enabled, `192.168.110.20` | PASS | `Get-NpsRadiusClient`; friendly name `SW` |
| SW1 to DC01 IP reachability | ping succeeds | PASS | User confirmed ping success |
| Cisco direct RADIUS test | successful authentication | PASS | `test aaa group radius Sara <redacted> legacy` → `User was successfully authenticated.` |
| RADIUS statistics after test | response counters increase | PENDING | Capture `show radius statistics` |
| NPS accept event | matching accept event for Sara/SW1 | PENDING | Event Viewer screenshot/export |
| PC01 SSH login to SW1 | Sara can establish SSH session | PENDING | PC01 screenshot and SW1 `show users` |
| Local fallback | works only when RADIUS unavailable; console retained | PENDING | Controlled test, keep console session open |

**Security follow-up:** A test password and RADIUS shared secret were exposed in the working transcript. Rotate both before further use. Do not copy the exposed values into this repository.
