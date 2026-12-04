# PC01 – Windows 10 domain client and SSH administration workstation

**Hostname:** `PC01` (verify the current hostname)  
**Domain:** `corp.local`  
**Expected address:** `192.168.110.139/24` (verify the current DHCP lease)  
**Role:** Sara's Windows workstation and SSH client for SW1

PC01 is not the RADIUS client. SW1 is the RADIUS client/NAS; PC01 simply starts an SSH session to SW1. RADIUS traffic flows from SW1 to DC01/NPS.

## 1. Identify the client and network configuration

Run in PowerShell:

```powershell
hostname
whoami
whoami /upn
ipconfig /all
Get-NetIPConfiguration
Get-NetAdapter | Format-Table Name,Status,LinkSpeed,MacAddress
```

Expected lab network: `192.168.110.0/24`, gateway `192.168.110.2`, DC01 `192.168.110.10`, SW1 `192.168.110.20`. Do not assume the DHCP address is unchanged; verify it.

## 2. Verify domain membership and domain-controller discovery

```powershell
systeminfo | findstr /B /C:"Host Name" /C:"Domain"
nltest /dsgetdc:corp.local
whoami /fqdn
whoami /groups
```

If `nltest` cannot locate a domain controller, check DNS configuration first. Domain clients should use the AD DNS server (`192.168.110.10`) for the `corp.local` domain, not an unrelated public DNS resolver.

DNS tests:

```powershell
ipconfig /all
Resolve-DnsName corp.local
Resolve-DnsName WIN-VASNOPCSMHH.corp.local
nslookup corp.local
nslookup WIN-VASNOPCSMHH.corp.local
```

Refresh the client DNS cache if necessary:

```powershell
ipconfig /flushdns
ipconfig /registerdns
```

## 3. Check basic IP connectivity

```powershell
ping 192.168.110.10   # DC01 / NPS
ping 192.168.110.20   # SW1 management address
ping 192.168.110.2    # VMnet8 NAT gateway
```

A failed ping does not always prove a host is down; ICMP may be blocked. Use the SSH TCP test below for the switch management service.

## 4. Check whether the OpenSSH client is installed

Windows 10 builds commonly include the OpenSSH client, but verify:

```powershell
Get-Command ssh.exe -ErrorAction SilentlyContinue
ssh -V
Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Client*'
```

If the optional capability is absent and you have administrative permission, install it:

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

## 5. Test the switch SSH service

```powershell
Test-NetConnection 192.168.110.20 -Port 22 -InformationLevel Detailed
```

Expected: `TcpTestSucceeded : True`. This tests TCP/22 only. It does not test RADIUS, because RADIUS authentication is initiated by SW1 and uses UDP to DC01.

## 6. Start an SSH session as the domain user

Use the NetBIOS domain form:

```powershell
ssh 'CORP\Sara'@192.168.110.20
```

Depending on the IOS image and SSH username parsing, this form may need adjustment. Enter the password only at the interactive SSH password prompt. Do not put a password in the command line, script, README, screenshot, or Git history.

If the server presents a first-time host-key prompt, verify that you are connecting to your lab switch before accepting it. If you rebuild the switch and its SSH host key changes, review the known-hosts entry rather than disabling host-key checking globally.

## 7. What a successful SSH login proves

A successful SSH login using Sara's domain credentials, together with a matching NPS accept event, proves the end-to-end path:

1. PC01 opens SSH/TCP 22 to SW1.
2. SW1 requests login authentication from the configured RADIUS server group.
3. NPS identifies SW1 by its RADIUS source IP (`192.168.110.20`).
4. NPS evaluates the domain account and matching Network Policy.
5. NPS returns Access-Accept; SW1 completes the SSH login.

A successful direct `test aaa` command proves the RADIUS exchange and credentials/policy, but does not by itself prove the VTY/SSH path. Capture both tests separately.

## 8. Troubleshooting commands

```powershell
# Current identity and groups in the current logon token
whoami
whoami /groups

# Domain-controller discovery
nltest /dsgetdc:corp.local

# DNS checks
Resolve-DnsName WIN-VASNOPCSMHH.corp.local
Resolve-DnsName corp.local

# Reachability checks
Test-Connection 192.168.110.10 -Count 4
Test-NetConnection 192.168.110.20 -Port 22

# SSH verbose diagnostics (do not publish output if it contains private host details)
ssh -vvv 'CORP\Sara'@192.168.110.20
```

Do not use `Test-NetConnection -Port 1812` to validate RADIUS. That cmdlet tests TCP, while this lab's RADIUS authentication uses UDP 1812.

## 9. If Sara's group membership was just changed

Sign out and sign back in to refresh the Windows logon token, then run:

```powershell
whoami /groups
```

This shows the groups in the current logon token. NPS still evaluates its policy against Active Directory when it receives the authentication request.

## 10. Current lab status

- PC01 is the intended Windows 10 SSH client; expected address `192.168.110.139` should be rechecked.
- Sara is the test domain account.
- Direct RADIUS authentication for Sara was successful from SW1.
- The actual PC01-to-SW1 SSH login is the next verification task and should be recorded with a redacted screenshot and matching NPS event.
