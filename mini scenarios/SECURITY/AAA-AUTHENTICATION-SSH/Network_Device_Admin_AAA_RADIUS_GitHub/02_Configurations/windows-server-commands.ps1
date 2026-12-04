# DC01 / Windows Server 2022 – command reference for the NPS/RADIUS lab
# Run elevated. Review CHANGE sections and adapt before applying.

# 1) Identity, network and AD domain
hostname
ipconfig /all
Get-NetIPConfiguration
Get-ADDomain | Format-List DNSRoot,NetBIOSName,DomainMode,PDCEmulator
Get-ADDomainController -Discover -DomainName corp.local

# 2) NPS role and service
Get-WindowsFeature NPAS*
Get-Service IAS -ErrorAction SilentlyContinue
# CHANGE only if NPAS is not installed:
# Install-WindowsFeature NPAS -IncludeManagementTools
# CHANGE only if service is stopped:
# Start-Service IAS
# Set-Service IAS -StartupType Automatic

# 3) NPS computer account membership in AD
Get-ADGroupMember -Identity 'RAS and IAS Servers' |
  Select-Object Name,ObjectClass,SamAccountName

# 4) Domain users and groups (read-only)
Get-ADUser Sara -Properties Enabled,LockedOut,PasswordExpired,MemberOf |
  Format-List Name,SamAccountName,Enabled,LockedOut,PasswordExpired,MemberOf
Get-ADPrincipalGroupMembership Sara | Select-Object Name,GroupScope,GroupCategory
Get-ADGroupMember -Identity 'GG_Network_Admins' -ErrorAction SilentlyContinue

# 5) Existing RADIUS clients – inspect before creating another
Get-NpsRadiusClient | Format-List Name,Address,Enabled,VendorName,AuthAttributeRequired
# Lab observation: existing client friendly name SW, address 192.168.110.20, enabled.

# 6) Firewall rules – inspect
Get-NetFirewallProfile | Format-Table Name,Enabled,DefaultInboundAction
Get-NetFirewallRule -DisplayName '*RADIUS*' -ErrorAction SilentlyContinue |
  Format-Table DisplayName,Enabled,Profile,Direction,Action

# CHANGE only if a suitable scoped authentication rule does not already exist:
# New-NetFirewallRule -DisplayName 'Lab NPS RADIUS Authentication from SW1' `
#   -Direction Inbound -Action Allow -Protocol UDP -LocalPort 1812 `
#   -RemoteAddress 192.168.110.20 -Profile Private

# CHANGE only if RADIUS accounting is configured and required:
# New-NetFirewallRule -DisplayName 'Lab NPS RADIUS Accounting from SW1' `
#   -Direction Inbound -Action Allow -Protocol UDP -LocalPort 1813 `
#   -RemoteAddress 192.168.110.20 -Profile Private

# 7) Service, UDP endpoint and DNS checks
Get-Service IAS
Get-NetUDPEndpoint -LocalPort 1812,1813 -ErrorAction SilentlyContinue |
  Select-Object LocalAddress,LocalPort,OwningProcess
Resolve-DnsName WIN-VASNOPCSMHH.corp.local
Resolve-DnsName corp.local

# 8) Discover event logs and inspect NPS events (log availability varies by build)
Get-WinEvent -ListLog '*Network*' | Select-Object LogName,IsEnabled,RecordCount
Get-WinEvent -ListLog '*NPS*' | Select-Object LogName,IsEnabled,RecordCount
Get-WinEvent -LogName 'Microsoft-Windows-NetworkPolicyServer/Operational' `
  -MaxEvents 30 -ErrorAction SilentlyContinue |
  Select-Object TimeCreated,Id,LevelDisplayName,Message | Format-List

# Never output or commit a real RADIUS shared secret or user password.
