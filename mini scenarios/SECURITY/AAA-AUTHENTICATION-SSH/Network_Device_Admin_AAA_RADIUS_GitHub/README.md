# Cisco Network Device Administration – Centralized AAA with Windows NPS (RADIUS)

A small EVE-NG lab for authenticating administrators who SSH to a Cisco switch by using Windows Server 2022 Network Policy Server (NPS) as a RADIUS server.

## Key point: only one EVE device node is required

The EVE-NG canvas contains:

- **One Cisco switch node: SW1**
- **One Cloud0 connector** linking SW1 to the VMware VMnet8 network

Cloud0 is a bridge/connector, not another emulated router or switch. Windows Server 2022 (DC01) and Windows 10 (PC01) remain VMware Workstation VMs outside EVE-NG.

## Lab objective

PC01's user (for example, `CORP\\Sara`) opens an SSH session to SW1. SW1 sends the login authentication request to DC01/NPS using RADIUS. NPS checks the user and an allowed Active Directory security group, then returns an Access-Accept or Access-Reject.

This lab is **SSH + RADIUS for network-device administration**. It is not an 802.1X port-authentication lab. PC01 is the SSH administration client; SW1 is the RADIUS client (NAS); DC01/NPS is the RADIUS server.

## Existing network plan

| Device | Role | Address |
|---|---|---:|
| DC01 / Windows Server 2022 | AD DS, DNS, NPS | `192.168.110.10/24` |
| PC01 / Windows 10 | SSH administration client | `192.168.110.139/24` (verify current lease) |
| SW1 / EVE-NG switch | RADIUS client and SSH server | `192.168.110.20/24` (proposed; check for conflicts first) |
| VMnet8 NAT gateway | Default gateway | `192.168.110.2` |
| Network | Existing VMware VMnet8 | `192.168.110.0/24` |

**No second subnet or second Windows NIC is required for this scenario.** The EVE-NG VM's first VMware network adapter must be connected to the same VMnet8 network. EVE Cloud0/pnet0 bridges to that first EVE adapter. Verify this in VMware Workstation before expecting Cloud0 to reach the Windows VMs.

## Project contents

- `01_Topology/` – diagram, IP plan, and EVE Cloud0 connection notes.
- `02_Configurations/` – SW1 SSH/RADIUS configuration plus Windows Server and Windows client PowerShell command references.
- `03_Documentation/` – objectives, detailed Windows Server NPS/AD runbook, Windows 10 SSH client runbook, troubleshooting, and protocol explanation.
- `04_Verification_Evidence/` – test checklist and places to add your own EVE/NPS screenshots.

## Recommended sequence

1. Confirm DC01 and PC01 are on VMnet8 and can communicate.
2. Confirm the EVE-NG VM's first adapter is also on VMnet8.
3. In EVE-NG, create a lab with one switch node and Cloud0; connect one switch port to Cloud0.
4. Configure SW1's management SVI as `192.168.110.20/24` (after checking the address is unused).
5. Verify SW1 can ping DC01 and PC01.
6. Configure NPS and add SW1 as a RADIUS client.
7. Configure SSH and RADIUS on SW1.
8. Run the direct RADIUS test from `SW1#` using `test aaa group radius <USERNAME> <PASSWORD> legacy`.
9. Test an actual SSH login from PC01 and verify the corresponding NPS accept event.
10. Test local fallback in a controlled maintenance window while keeping the console session open.
11. Save sanitized screenshots and command output in `04_Verification_Evidence/`.

## Safety and change-control notes

- Keep a working local console session to SW1 while applying AAA changes. Do not close it until remote SSH authentication is verified.
- Keep a tested local break-glass account. Do not remove local access during the first test.
- Use a unique strong shared secret on both SW1 and NPS; do not commit real secrets to GitHub. Replace placeholders locally and redact secrets in screenshots.
- Do not expose RADIUS UDP ports to the public Internet. Keep this lab on the private VMnet8 segment.
- RADIUS authentication for Cisco CLI login may require PAP-compatible NPS policy settings, depending on the IOS image and login method. For the isolated lab, enable only the method needed and keep the RADIUS exchange on the trusted private network. SSH encrypts the PC01-to-SW1 administrator session; classic RADIUS is not an end-to-end encrypted transport.
- IOS interface names and some AAA syntax vary by switch image. Adapt the example interface name and validate commands with `?` on your image.

## Completion status

This package is a practice guide and configuration template. The topology has not yet been verified in your EVE-NG environment. Mark the project complete only after you capture successful reachability, SSH, NPS event, RADIUS authentication, and local-fallback evidence.


## Verified progress – 4 December 2026

The Windows NPS role is installed and the `IAS` service is running on `WIN-VASNOPCSMHH`. The NPS computer account is listed in `RAS and IAS Servers`. NPS already had an enabled RADIUS client named `SW` at `192.168.110.20`. SW1 can ping DC01, and the direct Cisco command `test aaa group radius Sara <redacted> legacy` returned `User was successfully authenticated.`

**Not yet verified:** actual SSH login from PC01, matching NPS accept-event evidence, post-test RADIUS statistics capture, and controlled local-fallback test. The direct `test aaa` success does not replace the end-to-end SSH test.

## Windows command references

- `02_Configurations/windows-server-commands.ps1` – DC01/NPS/AD/DNS checks and carefully commented configuration commands.
- `02_Configurations/windows-client-commands.ps1` – PC01 identity, DNS, domain discovery, network checks and SSH commands.
- `03_Documentation/windows-server-nps-setup.md` – full Windows Server setup and troubleshooting.
- `03_Documentation/windows10-ssh-client.md` – full PC01 client workflow.
