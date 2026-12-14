# 02 – IOL Router Configuration (R2)

## Purpose
Prepare the Cisco IOL router for SSH/SCP-based configuration backup to the Windows Server.

## Router details
- Hostname: `R2`
- Interface: `Ethernet0/0`
- IP address: `192.168.110.22/24`
- Backup server: `192.168.110.10`
- Domain name configured: `corp.local`

## Connectivity and routing checks
```cisco
show ip interface brief
ping 192.168.110.10
show ip route
```

Observed:
- `Ethernet0/0` was `up/up` with `192.168.110.22`.
- `192.168.110.0/24` was directly connected.
- No default route was configured. This was acceptable because the router and server were in the same subnet.

## SSH key generation and SCP feature
The following commands were used:
```cisco
configure terminal
ip domain-name corp.local
crypto key generate rsa
```
When prompted for modulus size, `2048` was entered. The router reported successful RSA key generation and SSH enabled.

SCP was enabled on the router:
```cisco
ip scp server enable
```

Verification commands:
```cisco
end
show running-config | include ip scp
show ip ssh
```

**Important distinction:** `ip scp server enable` enables the router's SCP server feature. The successful outbound `copy ... scp:` operation additionally demonstrated that this IOL image had an SCP copy capability and could act as the SCP client for this transfer.

## Back up the running configuration
```cisco
copy running-config scp:
```
Interactive answers:
- Remote host: `192.168.110.10`
- Destination username: `Administrator`
- Destination filename: `C:/Network-Backups/R2/R2-running-config.txt`
- Password: entered privately at the router prompt

Observed result:
```text
1274 bytes copied
```

## Save running-config to startup-config
The first `copy startup-config scp:` attempt reported that non-volatile configuration memory was invalid or not present. The running configuration was then saved:
```cisco
copy running-config startup-config
```
At `Destination filename [startup-config]?`, press **Enter** to accept the default filename. Do not type `ok`.

The save succeeded, and `show startup-config` displayed the saved configuration.

## Back up startup-config
```cisco
copy startup-config scp:
```
Interactive answers:
- Remote host: `192.168.110.10`
- Destination username: `Administrator`
- Destination filename: `C:/Network-Backups/R2/R2-startup-config.txt`
- Password: entered privately at the router prompt

Observed result:
```text
1274 bytes copied
```

## Screenshot placeholders
Add screenshots of:
1. `show ip interface brief`.
2. Successful ping to `192.168.110.10`.
3. RSA key generation and SSH-enabled message.
4. SCP configuration verification.
5. Successful running-config transfer.
6. Successful startup-config save and transfer.

## Security note
Do not include passwords, private RSA keys, or unredacted sensitive configuration data in screenshots or public repositories.
