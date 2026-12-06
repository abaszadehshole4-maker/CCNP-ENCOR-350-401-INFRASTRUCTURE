# Troubleshooting Notes

## Browser repeatedly prompts for credentials

Possible areas to inspect:
- Confirm the client is signed in as `CORP\\sara`.
- Confirm the account password is correct and the account is not locked.
- Confirm Windows Authentication is enabled for the intended IIS site.
- Confirm Anonymous Authentication is configured as intended.
- Inspect IIS logs and Windows security logs.
- Check browser/intranet-zone behavior and whether Windows credentials are being sent automatically.

A credential prompt alone does not identify the root cause.

## HTTP 401 — Unauthorized

A 401 generally indicates that authentication was not accepted or the request did not complete an accepted authentication exchange. Inspect IIS authentication providers, client authentication behavior, account status, and relevant logs.

## HTTP 403 — Forbidden

A 403 commonly indicates that the request reached the site but access was not authorized, although the exact IIS substatus matters. Check IIS Authorization Rules, NTFS permissions, and the IIS log substatus.

## HTTPS certificate warning

A certificate warning can mean the certificate is untrusted, expired, or does not match the hostname/IP address used. It is separate from whether the user is authenticated. For a production deployment, use a certificate issued by a trusted CA and browse using a matching DNS name.

## Useful IIS log location

Default IIS W3C logs are commonly stored under:

```text
C:\\inetpub\\logs\\LogFiles
```

Check the HTTP status, substatus and Win32 status fields where available. Do not publish sensitive log data without reviewing it.
