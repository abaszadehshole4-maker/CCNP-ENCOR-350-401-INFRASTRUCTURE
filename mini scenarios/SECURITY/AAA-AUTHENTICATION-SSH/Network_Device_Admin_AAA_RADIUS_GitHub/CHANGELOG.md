# Changelog

## 1.1 – Windows command runbooks and verified lab update (2026-12-04)

- Expanded Windows Server 2022 NPS/AD DS runbook with PowerShell checks, role installation, service verification, AD registration checks, group membership, RADIUS client inspection, firewall scoping, event-log checks and troubleshooting.
- Added Windows Server command reference script.
- Expanded Windows 10 PC01 guide and added Windows client command reference script for DNS, domain discovery, network checks, OpenSSH and SSH verification.
- Updated SW1 template to match the verified lab names: `DC01-NPS`, `NPS-GROUP`, `SSH-LOGIN`, VLAN 110 and `192.168.110.20`.
- Recorded the actual NPS RADIUS client friendly name `SW` and its address `192.168.110.20`.
- Recorded successful direct Cisco-to-NPS authentication for Sara.
- Marked actual SSH login, NPS event evidence and RADIUS statistics capture as pending rather than claiming they were tested.
- Added credential rotation and GitHub redaction warnings.

## 1.0 – Starter package

- Defined the lab as SSH + RADIUS centralized AAA for Cisco switch administration.
- Simplified the topology to one EVE-NG switch node plus Cloud0.
- Reused the existing VMnet8 subnet `192.168.110.0/24`.
- Kept Windows Server 2022 and Windows 10 as external VMware VMs.
- Added Cisco IOS RADIUS/SSH template, NPS setup guide, verification checklist and screenshot placeholders.
