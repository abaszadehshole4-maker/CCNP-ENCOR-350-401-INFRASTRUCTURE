# 01 – Windows Server Preparation

## Purpose
Prepare the Windows Server VM to receive router configuration backups over SCP using the built-in OpenSSH Server.

## Server details
- Hostname: `WIN-VASNOPCSMHH`
- IP address: `192.168.110.10`
- Domain: `corp.local`
- SSH service: `sshd`
- SSH port: TCP/22
- Backup path: `C:\Network-Backups\R2`

## PowerShell commands used

Run PowerShell as Administrator.

### Check the OpenSSH Server service
```powershell
Get-Service sshd
```

### Configure automatic startup and start the service
```powershell
Set-Service -Name sshd -StartupType Automatic
Start-Service sshd
Get-Service sshd
```

Observed final status: `Running`.

### Verify the Windows Firewall rule
```powershell
Get-NetFirewallRule -Name OpenSSH-Server-In-TCP
```

Observed: rule enabled, inbound, and action Allow.

### Verify that SSH is listening on TCP/22
```powershell
Get-NetTCPConnection -LocalPort 22 -State Listen
```

Observed listeners:
- `0.0.0.0:22`
- `[::]:22`

### Create the backup directories
```powershell
New-Item -ItemType Directory -Path "C:\Network-Backups" -Force
New-Item -ItemType Directory -Path "C:\Network-Backups\R2" -Force
Get-ChildItem C:\Network-Backups
```

## Outcome
Windows OpenSSH was running, the inbound firewall rule was enabled, TCP/22 was listening, and the R2 backup directory was created.

## Screenshot placeholders
Add screenshots of:
1. `Get-Service sshd` showing Running.
2. `Get-NetFirewallRule` showing Enabled and Allow.
3. `Get-NetTCPConnection` showing TCP/22 listening.
4. The created `C:\Network-Backups\R2` directory.

## Security note
The lab used the Windows `Administrator` account for authentication. For production use, create a dedicated account with only the required write permissions to the backup directory. Never publish passwords or private keys.
