# 8. FortiGate CLI traffic logs and packet capture

No GUI is required. This section covers stored traffic logs, live packet sniffing, and an optional flow-debug procedure.

## A. Confirm that firewall policies request traffic logging

Policies 100–103 were designed with:

```fortios
set logtraffic all
```

Verify the live entries:

```fortios
show firewall policy
```

`logtraffic all` requests logging for all sessions matching the policy. Logs may be written when a session closes or is updated; they are not necessarily printed for each ICMP echo packet as it happens.

## B. Check memory logging support and status

```fortios
show full-configuration log memory setting
show full-configuration log memory filter
```

If memory logging is supported by this FortiOS build and disabled, enable it for this temporary lab exercise:

```fortios
config log memory setting
    set status enable
end
```

Make sure forward traffic is included in the memory filter:

```fortios
config log memory filter
    set severity information
    set forward-traffic enable
end
```

If the CLI says the memory log feature/command is unavailable, do not force it. Use the packet sniffer below, or configure a supported external log destination such as FortiAnalyzer/syslog in a separate exercise. Memory logs are volatile and are not a long-term archive.

## C. Filter and display memory traffic logs for VPC1

Generate traffic from VPC1 first, for example:

```text
ping 1.1.1.1
```

Then use the following FortiGate CLI sequence:

```fortios
execute log filter reset all
execute log filter device memory
execute log filter category traffic
execute log filter field srcip 10.10.10.10
execute log filter view-lines 20
execute log display
```

To inspect the current filter:

```fortios
execute log filter dump
```

If no records appear:

1. Confirm memory logging is enabled and forward traffic is enabled in the memory filter.
2. Confirm the matching policy has `set logtraffic all`.
3. Generate a new test flow and wait for the session to close/update.
4. Reset the filters and try a less specific search.
5. Check whether the FortiGate VM image supports local memory logging in its current build.

Typical fields in a forward traffic record include:

| Field | Meaning |
|---|---|
| `srcip` | Original source address |
| `dstip` | Destination address |
| `srcintf` | Incoming interface |
| `dstintf` | Outgoing interface |
| `action` | Accept, deny, close, timeout, etc. depending on the record |
| `policyid` | Firewall policy that matched the session |
| `service` | Matched service/protocol label |
| `trandisp` | Translation disposition, e.g. SNAT |
| `transip` | Translated source address, when logged |
| `sentbyte` / `rcvdbyte` | Bytes sent / received |

The exact fields vary by log type and FortiOS release. For VPC1 outbound traffic, policy ID 100 is expected if the VLAN10-to-Internet rule matched.

## D. Live packet capture with the FortiGate sniffer

This does not depend on stored logging being enabled. Generate traffic from VPC1 while the sniffer is running.

Capture packets involving VPC1:

```fortios
diagnose sniffer packet any 'host 10.10.10.10' 4 50 l
```

Capture only ICMP involving VPC1:

```fortios
diagnose sniffer packet any 'icmp and host 10.10.10.10' 4 50 l
```

Syntax elements:

- `any`: listen on all FortiGate interfaces.
- Filter in single quotes: select packets by host/protocol.
- `4`: print packet headers and interface names.
- `50`: stop after 50 packets.
- `l`: display local timestamps.

Press `Ctrl+C` to stop early. Packet-sniffer syntax and verbosity options are documented in the FortiOS CLI reference. The packet view is not the same as the session-oriented Forward Traffic log.

## E. Optional: Debug Flow for an accept/drop decision

Use this only when a packet is not behaving as expected. Debug Flow can produce a lot of output. Filter to one test host and stop it immediately after capturing a short trace.

```fortios
diagnose debug reset
diagnose debug flow filter addr 10.10.10.10
diagnose debug flow show function-name enable
diagnose debug enable
diagnose debug flow trace start 20
```

Generate one test ping from VPC1, then stop debugging:

```fortios
diagnose debug disable
diagnose debug reset
```

Do not leave debug enabled after the test. Debug Flow is a diagnostic trace, not the stored traffic log.

## F. What evidence to save

For the lab report, capture:

1. `show firewall policy` showing policy IDs and `set logtraffic all`.
2. `show full-configuration log memory setting` and filter output.
3. `execute log display` output showing VPC1 source address and policy ID, if local logs are available.
4. `diagnose sniffer packet` output showing ingress and egress packets for VPC1.
5. The R6 NAT translation table after a fresh outbound test.
