# Active Directory + IIS lab: verification commands
# Run AD commands on the Windows Server with the ActiveDirectory module.
# Run whoami commands on the Windows client while signed in as Sara.

# --- Windows Server: add Sara to the web users group ---
Add-ADGroupMember -Identity "GG_Web_Users" -Members "Sara"

# Verify group membership
Get-ADGroupMember -Identity "GG_Web_Users"

# Display useful account/group properties
Get-ADGroup "GG_Web_Users" -Properties GroupScope, GroupCategory |
    Select-Object Name, GroupScope, GroupCategory

# --- Windows Client: verify current identity ---
whoami

# Verify that the current logon token contains the web users group
whoami /groups | findstr /i "GG_Web_Users"

# Optional: list AD groups for Sara (requires AD module and connectivity)
# Get-ADPrincipalGroupMembership sara | Select-Object Name, GroupScope, GroupCategory

# --- Windows Server: verify HTTPS listener ---
Get-NetTCPConnection -LocalPort 443 -State Listen

# --- Windows Client: test TCP connectivity to IIS ---
Test-NetConnection 192.168.110.10 -Port 443

# Open the website in a browser; do not enter the URL as a PowerShell command.
# https://192.168.110.10
