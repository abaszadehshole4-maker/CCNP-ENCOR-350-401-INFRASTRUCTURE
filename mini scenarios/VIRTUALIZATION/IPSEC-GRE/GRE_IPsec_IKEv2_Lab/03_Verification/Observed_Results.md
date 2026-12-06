# Observed Verification Results

## IKEv2 SA – supplied output

```text
Tunnel-id Local                 Remote                fvrf/ivrf            Status
1         172.16.12.2/500       172.16.12.1/500       none/none            READY
      Encr: AES-CBC, keysize: 256, PRF: SHA256, Hash: SHA256, DH Grp:14, Auth sign: PSK, Auth verify: PSK
      Life/Active Time: 86400/159 sec
```

Interpretation: IKEv2 SA established with AES-CBC-256, SHA256, DH group 14 and PSK authentication.

## IPsec SA – supplied output

```text
interface: Tunnel0
    Crypto map tag: Tunnel0-head-0, local addr 172.16.12.1
   local  ident (addr/mask/prot/port): (172.16.12.1/255.255.255.255/47/0)
   remote ident (addr/mask/prot/port): (172.16.12.2/255.255.255.255/47/0)
   current_peer 172.16.12.2 port 500
    #pkts encaps: 35, #pkts encrypt: 35, #pkts digest: 35
    #pkts decaps: 34, #pkts decrypt: 34, #pkts verify: 34
    #send errors 0, #recv errors 0
   local crypto endpt.: 172.16.12.1, remote crypto endpt.: 172.16.12.2
```

Interpretation:
- Protocol 47 is GRE.
- 35 packets were encapsulated/encrypted.
- 34 packets were decapsulated/decrypted.
- No send or receive errors were reported.

## Status

| Test | Result |
|---|---|
| IKEv2 SA READY | PASS |
| GRE protocol 47 identified in IPsec SA | PASS |
| IPsec encryption/decryption counters | PASS |
| IPsec send/receive errors | 0 reported |
| Tunnel0 up/up on both routers | Not yet recorded |
| Tunnel endpoint ping | Not yet recorded |
| OSPF neighbor FULL | Not yet recorded |
| Remote LAN routes | Not yet recorded |
| LAN-to-LAN host connectivity | Not yet recorded |

Add future command outputs and test dates as remaining stages are completed.
