# Endpoint IP Configuration

Configure the four EVE-NG end hosts as follows.

| Endpoint | IPv4 address | Subnet mask | Default gateway |
|---|---|---|---|
| PC1 | 192.168.102.131 | 255.255.255.224 | 192.168.102.129 |
| PC2 | 192.168.103.173 | 255.255.255.240 | 192.168.103.171 |
| PC3 | 192.168.102.162 | 255.255.255.224 | 192.168.102.161 |
| PC4 | 192.168.103.178 | 255.255.255.240 | 192.168.103.177 |

## If using VPCS in EVE-NG

Enter the appropriate command on each VPCS console.

```text
PC1> ip 192.168.102.131/27 192.168.102.129
PC2> ip 192.168.103.173/28 192.168.103.171
PC3> ip 192.168.102.162/27 192.168.102.161
PC4> ip 192.168.103.178/28 192.168.103.177
```

Check the settings with `show` on each VPCS. Use `ping <destination-IP>` for reachability tests.

If using Windows guests, configure the same values through the Ethernet adapter's IPv4 properties. A DNS server can be left blank for the initial IP-only connectivity tests.
