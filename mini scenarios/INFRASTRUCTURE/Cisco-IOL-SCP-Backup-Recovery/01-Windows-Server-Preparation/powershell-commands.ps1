# Run in elevated PowerShell. Commands documented from the lab.
Get-Service sshd
Set-Service -Name sshd -StartupType Automatic
Start-Service sshd
Get-Service sshd
Get-NetFirewallRule -Name OpenSSH-Server-In-TCP
Get-NetTCPConnection -LocalPort 22 -State Listen
New-Item -ItemType Directory -Path "C:\Network-Backups" -Force
New-Item -ItemType Directory -Path "C:\Network-Backups\R2" -Force
Get-ChildItem C:\Network-Backups
