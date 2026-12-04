# PC01 / Windows 10 – domain client and SSH test command reference
# Run in PowerShell. Use Sara's account only for the interactive lab test.

# 1) Host, user and network identity
hostname
whoami
whoami /upn
whoami /groups
ipconfig /all
Get-NetIPConfiguration
Get-NetAdapter | Format-Table Name,Status,LinkSpeed,MacAddress

# 2) Domain and DNS checks
systeminfo | findstr /B /C:"Host Name" /C:"Domain"
nltest /dsgetdc:corp.local
Resolve-DnsName corp.local
Resolve-DnsName WIN-VASNOPCSMHH.corp.local
nslookup corp.local

# 3) Basic reachability
ping 192.168.110.10
ping 192.168.110.20
ping 192.168.110.2

# 4) OpenSSH client availability
Get-Command ssh.exe -ErrorAction SilentlyContinue
ssh -V
Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Client*'
# CHANGE only if OpenSSH Client is missing and you have admin permission:
# Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0

# 5) Check SSH TCP port on SW1
Test-NetConnection 192.168.110.20 -Port 22 -InformationLevel Detailed

# 6) Actual SSH test – enter password only at the interactive prompt
ssh 'CORP\Sara'@192.168.110.20

# 7) Verbose SSH diagnostics if needed
ssh -vvv 'CORP\Sara'@192.168.110.20

# 8) Refresh DNS cache if required
# ipconfig /flushdns
# ipconfig /registerdns

# IMPORTANT: Do not test RADIUS with Test-NetConnection -Port 1812.
# Test-NetConnection checks TCP; this lab uses RADIUS over UDP 1812.
# Do not put passwords in command lines, scripts, screenshots, or GitHub.
