# 04 – Troubleshooting and Lessons Learned

## 1. SCP password prompt timed out / Permission denied
Observed:
```text
% Password: timeout expired!
%Error writing scp://... (Permission denied)
```
The password prompt timed out. The transfer did not complete. Retry and enter the correct password promptly and privately. If permission errors persist, investigate SSH authentication and Windows folder permissions.

## 2. Destination username was confused with the destination path
The SCP copy prompts are separate:
- `Address or name of remote host` — server IP or hostname.
- `Destination username` — account name, in this lab `Administrator`.
- `Destination filename` — full destination path and filename.

Do not enter `C:/Network-Backups/R2` at the username prompt. Doing so caused IOS to interpret the first character as a host name and return an invalid hostname/IP error.

## 3. PowerShell command entered at Cisco IOS prompt
`Get-ChildItem` is a Windows PowerShell command, not a Cisco IOS command. Run it in PowerShell on the Windows Server, not at `R2#`.

## 4. Startup configuration missing or invalid
Observed:
```text
%% Non-volatile configuration memory invalid or not present
```
The router did not initially have a valid startup-config. Save the current running configuration:
```cisco
copy running-config startup-config
```
At the destination filename prompt, press Enter to accept `[startup-config]`. In this lab the save then succeeded and `show startup-config` displayed the configuration.

## 5. Invalid NVRAM filename caused by typing `ok`
Typing `ok` at `Destination filename [startup-config]?` made IOS try to use `ok` as the destination filename and caused an invalid argument error. Press Enter instead.

## 6. No default route
The routing table showed `192.168.110.0/24` directly connected on Ethernet0/0 and no gateway of last resort. A default route was not needed for this backup because both R2 (`192.168.110.22/24`) and the server (`192.168.110.10/24`) were on the same subnet.

## 7. Equal file hashes
Both backup files had the same SHA256 hash. This was expected because running-config was saved to startup-config before the second backup. Equal hashes are evidence of identical file contents, not a separate restore test.
