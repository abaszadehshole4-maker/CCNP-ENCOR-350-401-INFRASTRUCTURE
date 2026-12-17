# 4. Routing, deployment, and testing

## 4.1 FTD data-plane default route

FTD needs a data-plane default route for destinations that are not in its connected or more-specific routes.

Intended route:

```text
Destination: 0.0.0.0/0 (FMC may display/select any-ipv4)
Interface:   G0/1 (Outside)
Gateway:     Actual ISP router IP on the 192.168.1.0/24 link (VERIFY)
```

The IP `192.168.1.1` was discussed as an example next hop, but the ISP router address was not confirmed. Do not configure it unless it is verified on the ISP router.

If FMC asks for a gateway object, use a **Host** object containing the single confirmed next-hop address (for example, `192.168.1.1` only if verified). Do not use a `/24` network object as the gateway. The earlier overlap warning occurred while the next hop was being entered with `/24`; the gateway is a host address, not the whole outside subnet.

Before adding a route, inspect the existing FTD route table and FMC static-route list. Do not add a duplicate default route. There should be one intended active default route via G0/1 for this design.

FTD CLI verification:

```text
show route
```

Look for the default route (`0.0.0.0/0`) pointing out `G0/1` through the confirmed ISP next hop.

The Management0/0 routing table is separate from the FTD data-plane route. Do not replace the management gateway while configuring the data-plane default route.

## 4.2 ISP and R6 routing responsibilities

- The ISP router must have a route toward the actual R6 Loopback0 address (or a suitable route/default route that reaches R6).
- With Dynamic PAT on FTD, R6 sees the translated source `192.168.1.2`, not the original Corporate/Guest/Server subnet.
- R6 therefore needs a return path toward the FTD outside address/network via the ISP router, or a suitable default route through the ISP.
- A static route on R6 for `10.10.10.0/24` is relevant to a no-NAT design. It is not the route used for replies to a PAT-translated packet. Do not delete that existing route until its other uses are understood.
- Do not add separate R6 return routes for all three inside VLANs when the traffic is source-PATed to the same FTD outside IP.

The precise ISP-to-R6 next-hop addresses and link networks were not supplied in the conversation. Do not invent CLI next-hop values. Obtain them from `show ip interface brief` and `show ip route` on the ISP router and R6.

## 4.3 Confirm R6 Loopback0 address

On R6:

```cisco
show ip interface brief
show ip route
```

The loopback was referred to as both `198.51.100.1` and `198.51.100.10` in the lab discussion. Verify which address is actually configured. Use that exact host address in:

- The FMC network object `R6-LOOPBACK0` (Type: Host).
- The ACP destination network.
- The PC ping test.

Do not create both host objects unless both addresses truly exist and are intended destinations.

## 4.4 Recommended test order

### Corporate (known working path)

From the Corporate endpoint, confirm IP addressing:

```cmd
ipconfig
ping 10.10.10.1
```

Then ping the verified R6 loopback:

```cmd
ping <verified-R6-Loopback0-IP>
```

On FTD after generating traffic:

```text
show xlate
show route
```

Record the actual successful target and output. User reports Corporate VLAN 10 is working; the exact last ping output was not preserved in the conversation.

### Guest

From Guest PC `10.20.20.10` (as used in the test):

```cmd
ipconfig
ping 10.20.20.1
ping <verified-R6-Loopback0-IP>
```

The gateway ping succeeded. The R6 loopback ping did not succeed at the last recorded test. If it still fails, capture ACP connection events and `show xlate` after the test. Then check FTD default routing and the ISP/R6 return path. Do not repeatedly change an ACP/NAT rule already verified in FMC without evidence of a mismatch.

### Server

On the Windows Server VM, verify its actual address and default gateway first:

```cmd
ipconfig /all
```

The Server VLAN subnet is `10.30.30.0/24` and FTD gateway should be `10.30.30.1`; the server's individual IP was not confirmed. Ping the gateway, then the verified R6 loopback only after ACP, NAT, and routing are ready.

## 4.5 Troubleshooting order when a ping fails

1. **Endpoint addressing:** correct IP, /24 mask, correct default gateway, correct VLAN.
2. **Gateway:** endpoint can ping the FTD subinterface address.
3. **ACP:** correct source zone, destination Outside zone, source network, destination host, ICMP Echo Request, rule order, and connection event/log.
4. **NAT:** exact source zone, exact Outside zone, correct original source object, Dynamic translation, Destination Interface IP; check `show xlate` after traffic.
5. **FTD route:** `show route`; verify default route via G0/1 and the actual ISP next hop.
6. **ISP route:** verify a path to the R6 loopback.
7. **R6 return path:** verify a route back to `192.168.1.2` via ISP (or default route). With PAT, do not expect R6 to see `10.10.10.10` / `10.20.20.10` / `10.30.30.x` as the source.
8. **Destination:** verify the exact R6 loopback address and that it is up/up.

Do one test at a time and note the first hop where the expected packet stops.

## 4.6 Deployment checklist

Before Deploy:

- [ ] Correct interfaces and VLAN addresses checked in Device Management.
- [ ] Corporate, Guest, Server, and Outside security zones checked in Object Management.
- [ ] No rule references an empty or wrong interface object.
- [ ] Correct network objects created and selected.
- [ ] ACP saved.
- [ ] NAT policy saved.
- [ ] FTD default route verified; no duplicate added.
- [ ] R6 destination address confirmed.
- [ ] ISP and R6 routing checked.

After Deploy:

- [ ] Deployment status is successful.
- [ ] Corporate ping test recorded.
- [ ] Guest gateway and R6 test results recorded separately.
- [ ] Server test results recorded when ready.
- [ ] `show xlate` output captured during a test.
