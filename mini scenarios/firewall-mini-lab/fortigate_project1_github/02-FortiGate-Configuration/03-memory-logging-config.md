# 5. Memory logging configuration

The reported FortiGate configuration was:

```fortios
config log memory setting
    set status enable
end
```

This enables the in-memory log destination. Memory logs are temporary and can be overwritten or lost on reboot; they are not permanent log storage.

Memory filter:

```fortios
config log memory filter
    set severity information
    set forward-traffic enable
    set local-traffic disable
    set multicast-traffic enable
    set sniffer-traffic enable
    set ztna-traffic enable
    set anomaly enable
    set voip enable
    set gtp enable
end
```

## Meaning of the settings

| Setting | Observed value | Meaning |
|---|---|---|
| `status` | enable | Memory logging is enabled |
| `severity` | information | Information and more severe messages are eligible for logging |
| `forward-traffic` | enable | Forwarded/transit traffic logs are enabled in the filter |
| `local-traffic` | disable | Local-in/local-out traffic is excluded from this memory filter |
| `multicast-traffic` | enable | Multicast traffic category is included |
| `sniffer-traffic` | enable | Sniffer traffic category is included |
| `ztna-traffic` | enable | ZTNA traffic category is included |
| `anomaly` | enable | Anomaly logs are included |
| `voip` | enable | VoIP logs are included |
| `gtp` | enable | GTP logs are included |

The exact categories available can depend on FortiOS version and feature support. Enabling a category does not create events by itself; the corresponding feature/traffic must generate a log.

## Policy-level logging

Both firewall policies were configured with:

```fortios
set logtraffic all
```

Three parts matter for the expected traffic logs:

1. The policy must request logging (`set logtraffic all`).
2. The memory destination must be enabled (`set status enable`).
3. The memory filter must allow the forward-traffic category and an appropriate severity.

## Verification commands

```fortios
show full-configuration log memory setting
show full-configuration log memory filter
```
