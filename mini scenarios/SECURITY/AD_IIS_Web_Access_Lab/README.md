# Active Directory + IIS Web Access Lab
## Windows Server / Windows Client

A practical lab demonstrating domain-based authentication to an IIS website over HTTPS, using a Windows Server domain controller and a domain-joined Windows client.

> **Status:** Basic IIS access by `CORP\sara` was successful. Group-specific IIS authorization has **not yet been tested**. Do not describe the group restriction as completed until the negative and positive authorization tests have both passed.

## 1. Lab objectives

- Join a Windows client to the `corp.local` Active Directory domain.
- Create/use an Active Directory security group for web users.
- Add the domain user Sara to `GG_Web_Users`.
- Enable and test IIS Windows Authentication.
- Access the IIS website over HTTPS from the domain client.
- Distinguish authentication from authorization.
- Prepare a group-based authorization test.

## 2. Lab topology

| Component | Role | Address / identity |
|---|---|---|
| Windows Server | Active Directory Domain Services, DNS and IIS host | `192.168.110.10` |
| Active Directory domain | Domain | `corp.local` |
| Windows Client (PC01) | Domain-joined client | Record the current client IP in your screenshots/notes |
| Test user | Domain user | `CORP\sara` |
| Security group | Intended IIS access group | `GG_Web_Users` |
| Website | Default IIS website | `https://192.168.110.10` |

### Logical flow

```text
Windows Client (PC01)
Logged on as CORP\\sara
        |
        | HTTPS / TCP 443
        v
Windows Server (192.168.110.10)
IIS - Windows Authentication
        |
        | Domain authentication
        v
Active Directory (corp.local)
        |
        v
IIS returns the website
```

## 3. Completed work

- [x] Active Directory domain `corp.local` available.
- [x] Windows client joined to the domain.
- [x] Sara's account exists in Active Directory.
- [x] Security group `GG_Web_Users` exists.
- [x] Sara added to `GG_Web_Users`.
- [x] Group membership verified on the server.
- [x] Sara signed in as `CORP\\sara` on the client.
- [x] Sara's current logon token showed `CORP\\GG_Web_Users` as enabled.
- [x] IIS HTTPS listener on TCP 443 was previously verified.
- [x] Browser prompted for credentials; entering `CORP\\sara` credentials displayed the IIS default page.

## 4. Important remaining work

The successful browser test proves that Sara's credentials were accepted and the IIS page was returned. It does **not** by itself prove that IIS is restricting access to `GG_Web_Users`.

Next:
1. Inspect IIS Authentication settings.
2. Inspect IIS Authorization Rules.
3. Configure an explicit allow rule for `CORP\\GG_Web_Users` and remove/replace broad inherited allow rules as appropriate.
4. Test Sara (member) can access.
5. Test a separate domain user who is not a member cannot access.
6. Record the results and screenshots.

Perform authorization changes carefully and keep an administrator session available so you do not lock yourself out of management access.

## 5. Suggested screenshot checklist

Save your screenshots in `04_Screenshots/` and use descriptive filenames:

- `01-server-ipconfig.png`
- `02-client-domain-membership.png`
- `03-ad-group-membership-server.png`
- `04-sara-whoami.png`
- `05-sara-token-group-membership.png`
- `06-iis-authentication-settings.png`
- `07-iis-https-binding.png`
- `08-browser-https-success.png`
- `09-iis-authorization-rules.png`
- `10-nonmember-access-denied.png`

Remove or blur passwords, tokens, private keys, and any sensitive personal information before publishing.

## 6. Repository contents

- `01_Documentation/` — lab guide and concepts.
- `02_PowerShell_Commands/` — commands used and verification commands.
- `03_Test_Results/` — observed results and test record.
- `04_Screenshots/` — add your own screenshots.
- `05_Troubleshooting/` — troubleshooting notes.
