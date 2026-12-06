# Test Record

Record the date, machine, account and observed output for each test. Add screenshots in `04_Screenshots/`.

| Test | Expected result | Observed result | Status |
|---|---|---|---|
| AD group membership on server | Sara is listed in `GG_Web_Users` | Sara listed; `SamAccountName: sara` | PASS |
| Client identity | `corp\\sara` | `corp\\sara` | PASS |
| Client token group | `CORP\\GG_Web_Users` appears enabled | Group appeared as enabled | PASS |
| HTTPS browser access | IIS page displayed for Sara | Credential prompt appeared; after entering `CORP\\sara` credentials, IIS default page displayed | PASS |
| Group-specific IIS allow rule | Only `GG_Web_Users` members allowed | Not yet tested | PENDING |
| Non-member denial | Non-member receives access denied | Not yet tested | PENDING |

## Interpretation

The completed browser test demonstrates successful access after providing Sara's domain credentials. It does not yet demonstrate that IIS authorization is restricted to `GG_Web_Users`.

## Notes

- Earlier, the browser displayed a credentials prompt.
- Sara's credentials were accepted and the IIS default page (Internet Information Services) appeared.
- Continue with inspection and configuration of IIS Authorization Rules, then perform positive and negative group-membership tests.
