# Cisco IOL Router Configuration Backup using SCP

## Project status

**Completed:** Windows Server OpenSSH preparation, R2 SSH/SCP setup, running-config backup, startup-config backup, and SHA256 integrity comparison.

**Not yet completed:** Configuration restoration/recovery test. This project intentionally stops before modifying R2 for a recovery exercise.

## Lab topology

| Component | Details |
|---|---|
| Router | Cisco IOL, hostname `R2` |
| Router interface | `Ethernet0/0` |
| Router IP | `192.168.110.22/24` |
| Backup server | Windows Server VM in VMware Workstation |
| Server hostname | `WIN-VASNOPCSMHH` |
| Server IP | `192.168.110.10/24` |
| Windows domain | `corp.local` |
| Transfer method | SCP over OpenSSH (TCP/22) |
| Backup directory | `C:\Network-Backups\R2` |

The router and server are on the same `192.168.110.0/24` subnet. A default gateway was not required for this direct same-subnet transfer.

## Folder guide

- `01-Windows-Server-Preparation` — PowerShell commands used to enable and verify OpenSSH and create backup folders.
- `02-IOL-Router-Configuration` — IOS commands and configuration notes for R2.
- `03-Backup-Files-and-Verification` — backup inventory, hashes, and verification procedure.
- `04-Troubleshooting-and-Lessons` — issues encountered and their explanations.
- `05-Recovery-Test-Next-Stage` — reserved for the future restore test; no recovery has been performed yet.

## Results

Two files were transferred successfully from R2 to Windows Server:

- `R2-running-config.txt` — 1,274 bytes
- `R2-startup-config.txt` — 1,274 bytes

Both files returned this SHA256 hash:

```text
87487125183A263DB4129358507B0EAE4B3569A404EC30771D1BFD90A294A783
```

Matching SHA256 hashes indicate that the two files are byte-for-byte identical. This was expected because the running configuration was saved to startup-config before the startup-config backup was taken.

## Important security notes

- Do not commit passwords, private keys, or sensitive configuration data to a public GitHub repository.
- Review configuration files before publishing. They may contain usernames, addressing, keys, or other operational details.
- The lab used the Windows `Administrator` account for the SCP transfer. For a production environment, prefer a dedicated least-privilege account and restrict its access to the backup directory.
- Treat this as a lab exercise, not a production backup architecture.

## Current stopping point

The backup and integrity checks are complete. No configuration recovery has been attempted. The next planned activity is a controlled restore exercise, after confirming a safe rollback plan and preserving the original backup files.
