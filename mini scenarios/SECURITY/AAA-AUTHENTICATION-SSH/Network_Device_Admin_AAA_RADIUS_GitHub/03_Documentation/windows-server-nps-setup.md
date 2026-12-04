# Windows Server 2022 – AD DS, DNS and NPS/RADIUS runbook

**Lab server:** `WIN-VASNOPCSMHH`  
**Domain:** `corp.local` (NetBIOS: `CORP`)  
**Server address:** `192.168.110.10/24`  
**Role:** Domain Controller, DNS and Network Policy Server (NPS)

This guide records the commands and GUI actions used in the lab. Run PowerShell commands in an elevated PowerShell window unless stated otherwise. Commands that change configuration are marked **CHANGE**. Review the values before running them.

> **Security:** Never commit real passwords, RADIUS shared secrets, private keys, or credential-bearing command history to GitHub. A test password was exposed in the lab transcript; change it before using the account again. Rotate the RADIUS shared secret because it was also displayed during the lab. Replace all secret placeholders locally and redact screenshots.

## 1. Confirm domain and server identity

```powershell
hostname
whoami
ipconfig /all
Get-ADDomain | Format-List DNSRoot,NetBIOSName,DomainMode,DomainControllersContainer,PDCEmulator
Get-ADDomainController -Discover -DomainName corp.local
```

Expected domain values: `corp.local`, `CORP`; the domain controller in this lab is `WIN-VASNOPCSMHH.corp.local`.

## 2. Check whether NPS is installed

```powershell
Get-WindowsFeature NPAS*
Get-Service IAS -ErrorAction SilentlyContinue
```

If `NPAS` is `Available`, install the role and management tools.

**CHANGE – install NPS:**

```powershell
Install-WindowsFeature NPAS -IncludeManagementTools
```

Verify:

```powershell
Get-WindowsFeature NPAS*
Get-Service IAS
Get-Service IAS | Format-List Name,DisplayName,Status,StartType
```

Expected: `NPAS` is `Installed`; service `IAS` (Network Policy Server) is `Running`.

If it is installed but stopped:

```powershell
Start-Service IAS
Set-Service IAS -StartupType Automatic
```

Do not repeatedly reinstall the role if it is already installed. Diagnose the service and event logs first.

## 3. Register NPS in Active Directory

GUI path: **Server Manager → Tools → Network Policy Server**. Right-click **NPS (Local)** and choose **Register server in Active Directory**. Confirm the dialog.

The menu may be unavailable/greyed out when the server is already registered or when the console context/permissions do not permit the action. Verify the computer account's membership in the AD security group instead of assuming that a grey menu means failure:

```powershell
Get-ADGroupMember -Identity 'RAS and IAS Servers' |
    Select-Object Name,ObjectClass,SamAccountName
```

Observed in this lab: `WIN-VASNOPCSMHH$` was listed as a computer member of `RAS and IAS Servers`. This confirms the required group membership; retain the NPS console registration check as an additional verification.

To inspect the group object:

```powershell
Get-ADGroup -Identity 'RAS and IAS Servers' -Properties DistinguishedName,GroupScope,GroupCategory
```

## 4. Create and manage the network-administrator group

Recommended least-privilege design: use a dedicated **Global / Security** group such as `GG_Network_Admins`, rather than granting network-device access to all `Domain Users`.

GUI: **Server Manager → Tools → Active Directory Users and Computers**. Create the group in the chosen OU, then add only approved lab accounts such as Sara.

Read-only PowerShell checks:

```powershell
Get-ADGroup -Identity 'GG_Network_Admins' -Properties GroupScope,GroupCategory
Get-ADGroupMember -Identity 'GG_Network_Admins' |
    Select-Object Name,SamAccountName,ObjectClass
Get-ADUser -Identity Sara -Properties Enabled,MemberOf,UserPrincipalName |
    Format-List Name,SamAccountName,Enabled,UserPrincipalName,MemberOf
```

Optional **CHANGE** examples (adjust OU and group names first):

```powershell
# Create a global security group in the default Users container.
New-ADGroup -Name 'GG_Network_Admins' -SamAccountName 'GG_Network_Admins' `
  -GroupScope Global -GroupCategory Security -Path 'CN=Users,DC=corp,DC=local'

# Add Sara to the group.
Add-ADGroupMember -Identity 'GG_Network_Admins' -Members 'Sara'

# Confirm membership.
Get-ADGroupMember -Identity 'GG_Network_Admins'
```

If Sara was just added to a group, sign out and back in on PC01 (or obtain a fresh logon token) before relying on the new group membership in an interactive Windows session. NPS evaluates the AD group condition during authentication.

## 5. Inspect the RADIUS client list

GUI: **NPS → RADIUS Clients and Servers → RADIUS Clients**.

PowerShell:

```powershell
Get-NpsRadiusClient | Format-List Name,Address,Enabled,VendorName,AuthAttributeRequired
```

Observed in this lab:

```text
Name      : SW
Address   : 192.168.110.20
Enabled   : True
VendorName: RADIUS Standard
```

The NPS friendly name is `SW` (not `SW1`). This is acceptable: the friendly name is only a label. NPS identifies the RADIUS client by the source IP address. The address must match SW1's RADIUS source address, `192.168.110.20`.

The shared secret must match on both systems. Do not print it to the terminal, screenshots, or GitHub. If a client already exists, edit/inspect that entry rather than creating a duplicate.

## 6. Add a RADIUS client in the NPS console (only if absent)

1. Expand **RADIUS Clients and Servers → RADIUS Clients**.
2. Right-click **RADIUS Clients → New**.
3. Friendly name: `SW` or `SW1` (choose one label and document it).
4. Address: `192.168.110.20`.
5. Vendor: `RADIUS Standard` is acceptable for this basic lab if the Cisco-specific option is unavailable.
6. Enable the client.
7. Enter a strong unique shared secret and confirm it.
8. Save.

If the wizard reports a duplicate client name or database access error, inspect the existing entries first:

```powershell
Get-NpsRadiusClient
```

Do not delete an existing client merely to clear the error. Check both the friendly name and IP address.

## 7. Create the NPS Network Policy

GUI path: **NPS → Policies → Network Policies → New**.

Recommended policy name: `SW1-SSH-Admins` (the interactive lab policy was named `SW1-SSH-Authentication`).

Suggested settings for the isolated lab:

1. **Network access server type:** `Unspecified`.
2. **Conditions:** `Windows Groups` → select `CORP\GG_Network_Admins` (or the explicitly chosen test group).
3. **Access Permission:** `Grant access`.
4. **Authentication Methods:** the lab test succeeded with PAP-compatible RADIUS authentication. Use only the method required by the switch and policy; do not enable every legacy method indiscriminately.
5. Leave unrelated constraints and RADIUS attributes at their defaults for the first controlled test.
6. Finish, ensure the policy is enabled, and review its order. NPS evaluates matching policies in order.

**Important distinction:** The earlier lab walkthrough selected a broad group condition while the repository's recommended design uses a dedicated admin group. Before calling the policy production-ready, inspect the actual Windows Groups condition and replace broad membership (for example, `Domain Users`) with the dedicated group. `Grant access` alone does not establish least privilege.

### PAP security note

PAP is not encrypted end-to-end by itself. Classic RADIUS protects the password field using the shared secret mechanism, but the whole RADIUS exchange is not encrypted like an SSH session. PAP is used here only for a controlled, isolated VMnet8 learning lab because it produced a successful test with this IOS/NPS combination. Do not expose RADIUS to untrusted networks. For real deployments, follow current vendor security guidance and use a protected management/RADIUS transport and stronger supported authentication design.

## 8. Windows Firewall – allow only the lab switch

First inspect existing rules:

```powershell
Get-NetFirewallProfile | Format-Table Name,Enabled,DefaultInboundAction
Get-NetFirewallRule -DisplayName '*RADIUS*' -ErrorAction SilentlyContinue |
    Format-Table DisplayName,Enabled,Profile,Direction,Action
```

If no suitable scoped rule exists, create a private-profile inbound rule restricted to SW1's source address.

**CHANGE – authentication (UDP 1812):**

```powershell
New-NetFirewallRule -DisplayName 'Lab NPS RADIUS Authentication from SW1' `
  -Direction Inbound -Action Allow -Protocol UDP -LocalPort 1812 `
  -RemoteAddress 192.168.110.20 -Profile Private
```

**CHANGE – accounting (UDP 1813), only if accounting is configured:**

```powershell
New-NetFirewallRule -DisplayName 'Lab NPS RADIUS Accounting from SW1' `
  -Direction Inbound -Action Allow -Protocol UDP -LocalPort 1813 `
  -RemoteAddress 192.168.110.20 -Profile Private
```

Inspect the created rules:

```powershell
Get-NetFirewallRule -DisplayName 'Lab NPS RADIUS*' |
  Get-NetFirewallPortFilter
Get-NetFirewallRule -DisplayName 'Lab NPS RADIUS*' |
  Get-NetFirewallAddressFilter
```

Do not open RADIUS ports to `Any` or to public profiles for this lab. Do not assume that a TCP port test verifies RADIUS: RADIUS uses UDP.

## 9. Verify the NPS listener and service

```powershell
Get-Service IAS
Get-NetUDPEndpoint -LocalPort 1812,1813 -ErrorAction SilentlyContinue |
  Select-Object LocalAddress,LocalPort,OwningProcess
```

The endpoint query is a diagnostic aid; results can vary by Windows build and service state. A successful RADIUS authentication test plus NPS event log is stronger evidence than a port-listener query alone.

## 10. Review NPS events and accounting logs

GUI: **Event Viewer → Custom Views → Server Roles → Network Policy and Access Services** (the exact view may vary by Windows build).

PowerShell event-log discovery:

```powershell
Get-WinEvent -ListLog '*Network*' | Select-Object LogName,IsEnabled,RecordCount
Get-WinEvent -ListLog '*NPS*' | Select-Object LogName,IsEnabled,RecordCount
```

Query the NPS operational log if present (replace the log name with the exact name returned above):

```powershell
Get-WinEvent -LogName 'Microsoft-Windows-NetworkPolicyServer/Operational' `
  -MaxEvents 30 -ErrorAction SilentlyContinue |
  Select-Object TimeCreated,Id,LevelDisplayName,Message | Format-List
```

NPS text accounting logs, if enabled, are commonly stored under `%SystemRoot%\System32\LogFiles`. Inspect the configured logging path in the NPS console rather than assuming a fixed path.

Record the timestamp, username, client IP, accept/reject result and reason code in the evidence log. Never record passwords or shared secrets.

## 11. Useful AD/DNS and connectivity checks

```powershell
# Server network configuration
ipconfig /all
Get-NetIPConfiguration

# Confirm DNS resolution of the domain controller name
Resolve-DnsName WIN-VASNOPCSMHH.corp.local
Resolve-DnsName corp.local

# Confirm domain and DC discovery
nltest /dsgetdc:corp.local
Get-ADDomainController -Discover -DomainName corp.local

# Check domain user
Get-ADUser Sara -Properties Enabled,LockedOut,PasswordExpired |
  Format-List SamAccountName,Enabled,LockedOut,PasswordExpired

# Check group membership
Get-ADPrincipalGroupMembership Sara | Select-Object Name,GroupScope,GroupCategory
```

## 12. Lab-specific facts and current status

- NPS role installed successfully with `Install-WindowsFeature NPAS -IncludeManagementTools`.
- `Get-Service IAS` showed `Running`.
- AD domain query confirmed `corp.local`; DC hostname is `WIN-VASNOPCSMHH`.
- `WIN-VASNOPCSMHH$` appeared in `RAS and IAS Servers` group membership.
- Existing NPS RADIUS client `SW` was enabled at `192.168.110.20`.
- Direct Cisco RADIUS authentication test for `Sara` returned `User was successfully authenticated.`
- Actual SSH login from PC01 and event-log screenshot still need to be captured.

