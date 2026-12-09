# Pre-checks and Configuration Order

## A. Save and inspect before changing anything

On every router:

```cisco
show version
show ip interface brief
show running-config
show ip route
```

On the existing BGP routers (R2, R3, R7 and R8):

```cisco
show ip bgp summary
show ip bgp
show running-config | section router bgp
```

Save the current configurations to your lab notes or a local text file. Do not remove existing neighbor statements or loopbacks.

## B. Check the proposed IGP extension

The repository proposes the following addresses:

- R1–R2: R1 `10.0.12.1/30`, R2 `10.0.12.2/30`.
- R1–R5: `10.0.15.1/30` and `10.0.15.2/30`.
- R3–R4: R3 `10.0.34.1/30`, R4 `10.0.34.2/30`.
- R5 LAN: `192.168.10.0/24`.
- R4 LAN: `192.168.40.0/24`.

R2's `10.0.12.2`, R3's `10.0.34.1`, and all current BGP transit interfaces are based on the outputs supplied during the BGP lab. The peer addresses and new R1/R4/R5 links are proposed. Confirm that no address conflict exists.

## C. Suggested order

1. Configure and verify R1 and R5 OSPF Area 0/Area 10.
2. Add R2's OSPF Area 0 interface and verify the R1–R2 adjacency.
3. Configure R3 and R4 EIGRP AS 100; verify the adjacency and branch LAN.
4. Add the redistribution route-maps and commands on R2.
5. Add the redistribution route-maps and commands on R3.
6. Verify the original BGP sessions again.
7. Test route propagation in both directions and then test end-to-end traffic.

## D. Useful rollback approach

If a stage fails, do not erase the router configuration. Remove only the commands added in the current stage after saving the exact error and current `show` outputs. Use `no router ospf 10`, `no router eigrp 100` or `no route-map ...` only when you are certain the process or policy was created exclusively for this lab and is not shared with another exercise.

## E. Common IOS/IOL differences

- Some images support classic `router eigrp 100` while others prefer named EIGRP mode. This package uses classic mode for compatibility with common IOL images.
- Interface numbering must match your image and EVE topology.
- If an image rejects `show ip bgp`, try `show bgp ipv4 unicast` only if that syntax is supported by the platform; record the image version.
- If an image rejects a route-map option on `redistribute`, do not remove the filtering casually. Share the exact error and IOS version so the syntax can be adapted safely.
