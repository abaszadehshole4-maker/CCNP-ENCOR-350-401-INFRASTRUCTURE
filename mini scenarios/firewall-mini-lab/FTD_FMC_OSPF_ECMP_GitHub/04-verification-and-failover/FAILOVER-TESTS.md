# ECMP validation, load sharing, failure and recovery

## Test 1 – Baseline

**Objective:** Prove both paths are available before inducing a failure.

1. Confirm both FTD OSPF neighbors are FULL.
2. Confirm R6-R9 and R10-R9 OSPF neighbors are FULL.
3. Confirm FTD's route to `198.51.100.1/32` has both equal-cost next hops.
4. Save the route output and neighbor output as screenshots.

Pass criteria: both paths are installed with the expected equal metric.

## Test 2 – Load-sharing behaviour

**Objective:** Understand that ECMP is flow/hash based rather than round-robin per packet.

1. Use multiple independent test flows, where practical (different source hosts, destination addresses, protocols or source/destination ports).
2. Capture or count traffic on each FTD egress interface.
3. Do not expect one continuous ping from one host to alternate paths every packet.
4. Record which flows use ISP1 and ISP2.

Pass criteria: path selection is consistent with the ECMP hashing mechanism; more than one independent flow can be distributed across the available paths.

## Test 3 – Simulate ISP1 link failure

**Objective:** Verify route convergence to ISP2 when the FTD–R6 adjacency is lost.

1. Record baseline OSPF neighbor and route outputs.
2. On R6, shut down only Ethernet0/0 (the FTD-facing interface). Do not shut down R6 Ethernet0/1, because it is the R6-R9 path.
3. On FTD, verify R6 neighbor disappears while R10 remains FULL.
4. Verify `198.51.100.1/32` remains reachable through next hop `192.168.2.1` on `NEW-ISP2-TO-FTD`.
5. Record the route table and test connectivity if the lab's ACL/return routes allow it.

R6 command:

```cisco
configure terminal
interface Ethernet0/0
 shutdown
end
```

Pass criteria: FTD removes the failed path and retains the path through R10 after OSPF convergence.

## Test 4 – Restore ISP1

**Objective:** Verify the OSPF adjacency and equal-cost route recover.

On R6:

```cisco
configure terminal
interface Ethernet0/0
 no shutdown
end
```

On FTD:

```text
show ospf neighbor
show route 198.51.100.1
```

Pass criteria: R6 neighbor returns FULL and, after convergence, both equal-cost next hops are reinstalled if their metrics remain equal.

## Safety and test discipline

- Perform these tests only in the isolated EVE-NG lab.
- Use only the specific lab transit interface named in each test.
- Record the original state before making a change.
- Restore the interface immediately after the test.
- Do not shut down G0/1 or G0/2 from an uncertain console context; confirm the target device and interface first.
- A routing failover does not guarantee every pre-existing stateful connection survives unchanged. New flows after convergence are the simplest test.
