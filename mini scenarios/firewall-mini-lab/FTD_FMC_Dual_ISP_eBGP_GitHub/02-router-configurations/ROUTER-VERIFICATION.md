# Router Verification and Expected Session States

## R9

```cisco
show ip bgp summary
show ip bgp 198.51.100.1
show ip route 198.51.100.1
```

Expected BGP neighbors:

- `172.16.12.1`, remote AS 65010 (R6).
- `172.16.29.1`, remote AS 65020 (R10).

## R6

```cisco
show ip bgp summary
show ip bgp 198.51.100.1
show ip route 198.51.100.1
```

Expected BGP neighbors:

- `172.16.12.2`, remote AS 65030 (R9).
- `192.168.1.2`, remote AS 65001 (FTD).

## R10

```cisco
show ip bgp summary
show ip bgp 198.51.100.1
show ip route 198.51.100.1
```

Expected BGP neighbors:

- `172.16.29.2`, remote AS 65030 (R9).
- `192.168.2.2`, remote AS 65001 (FTD).

## BGP state interpretation

- `Established`: BGP TCP session is up and route exchange can occur.
- `Idle`: session is not currently attempting or cannot start; investigate configuration and reachability.
- `Active`: BGP is attempting to establish the TCP session but has not completed it; check peer IP/AS, TCP 179 reachability and interface state.
- `Connect`: TCP connection attempt is in progress.
- A numeric value in `State/PfxRcd` generally indicates the number of prefixes received from that neighbor. `0` can mean the session is established but no prefixes are being received.

## Do not confuse OSPF and BGP states

- OSPF neighbor state: `FULL`.
- BGP neighbor state: `Established`.
