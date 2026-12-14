Get-ChildItem C:\Network-Backups\R2
Get-FileHash C:\Network-Backups\R2\R2-running-config.txt
Get-FileHash C:\Network-Backups\R2\R2-startup-config.txt
Compare-Object `
  (Get-Content C:\Network-Backups\R2\R2-running-config.txt) `
  (Get-Content C:\Network-Backups\R2\R2-startup-config.txt)
