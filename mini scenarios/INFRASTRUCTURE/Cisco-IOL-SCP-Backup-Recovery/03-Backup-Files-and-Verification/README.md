# 03 – Backup Files and Verification

## Backup files created
Location on Windows Server:
`C:\Network-Backups\R2`

| File | Size observed | Transfer result |
|---|---:|---|
| `R2-running-config.txt` | 1,274 bytes | Successful |
| `R2-startup-config.txt` | 1,274 bytes | Successful |

## Verify file inventory
Run in Windows PowerShell:
```powershell
Get-ChildItem C:\Network-Backups\R2
```

## Calculate SHA256 hashes
```powershell
Get-FileHash C:\Network-Backups\R2\R2-running-config.txt
Get-FileHash C:\Network-Backups\R2\R2-startup-config.txt
```

Observed SHA256 for both files:
```text
87487125183A263DB4129358507B0EAE4B3569A404EC30771D1BFD90A294A783
```

## Compare file contents
Optional line-by-line comparison:
```powershell
Compare-Object `
  (Get-Content C:\Network-Backups\R2\R2-running-config.txt) `
  (Get-Content C:\Network-Backups\R2\R2-startup-config.txt)
```
No output from `Compare-Object` means the text content is identical.

## Interpretation
Matching SHA256 hashes mean the two files are byte-for-byte identical with extremely high confidence. This was expected in this lab because the running configuration was saved to startup-config before the startup-config backup was taken.

The hash verifies the files as they exist now; it does not by itself prove that the router's configuration is correct or that a future restore will succeed.

## Screenshot placeholders
Add screenshots of:
1. PowerShell directory listing showing both files.
2. SHA256 output for both files.
3. Optional `Compare-Object` command with no differences.

## Preserve the baseline
Keep the original two backup files unchanged until a separate recovery exercise has been planned and safely completed.
