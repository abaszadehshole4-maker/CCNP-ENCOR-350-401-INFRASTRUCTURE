# Lab Guide: Active Directory-Controlled IIS Website

## Environment

- Domain: `corp.local`
- Server / IIS host: `192.168.110.10`
- Client: Windows PC01, joined to `corp.local`
- Test user: `CORP\\sara`
- AD security group: `GG_Web_Users`
- Website URL: `https://192.168.110.10`

Update this document if your lab addresses or names change.

## Part A — Active Directory group membership

On Windows Server, in an elevated PowerShell session:

```powershell
Add-ADGroupMember -Identity "GG_Web_Users" -Members "Sara"

Get-ADGroupMember -Identity "GG_Web_Users"
```

Expected membership includes the Sara user object, with `SamAccountName` equal to `sara`.

The two commands below are equivalent:

```powershell
Get-ADGroupMember -Identity "GG_Web_Users"
Get-ADGroupMember GG_Web_Users
```

## Part B — Verify the client logon and group token

Sign in to PC01 as the domain user. In PowerShell:

```powershell
whoami
whoami /groups | findstr /i "GG_Web_Users"
```

Expected:
- `whoami` returns `corp\\sara`.
- The group listing contains `CORP\\GG_Web_Users` and indicates that it is enabled.

If group membership was added after Sara's current sign-in, sign out and sign in again to refresh the logon token.

## Part C — Test the IIS site

On PC01, open a web browser and navigate to:

```text
https://192.168.110.10
```

If the browser prompts for credentials, enter:

```text
Username: CORP\\sara
Password: Sara's domain password
```

Do not put the password in screenshots, GitHub files, scripts, or documentation.

A certificate warning can occur in a lab if the server certificate is self-signed or the issuing CA is not trusted by the client. A certificate warning is distinct from an authentication failure. For a production environment, use a certificate trusted by client devices and a DNS name that matches the certificate.

## Part D — Authentication versus authorization

**Authentication** answers: "Who is the user?" In this lab, IIS Windows Authentication validates the domain identity.

**Authorization** answers: "Is this authenticated user allowed to access this resource?" This is where IIS Authorization Rules can allow `CORP\\GG_Web_Users` and deny users outside the group.

A successful login and display of the IIS page proves basic access for Sara. It does not prove that access is restricted to the intended group.

## Part E — Group-based authorization (next exercise)

Before changing settings, inspect the current IIS authorization rules and note whether broad inherited rules such as `Allow All Users` are present.

In IIS Manager:
1. Select the intended website.
2. Open **Authorization Rules**.
3. Review existing rules and inheritance.
4. Plan an explicit allow rule for `CORP\\GG_Web_Users`.
5. Remove or replace broad allow rules only after confirming the intended rule order and scope.
6. Test with Sara, who is a member.
7. Test with a separate domain account that is not a member.

Expected results:
- Sara: allowed.
- Non-member test account: denied.

Do not use the Administrator account as the non-member test. Keep administrative access available while changing authorization rules.
