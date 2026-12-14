# 02 - ISP Router and EVE Cloud Design

## Goal

Add R6 as the lab ISP/upstream router without changing the existing FTD HA cabling or management connections.

## Existing design to preserve

- FTD1 G0/3 and FTD2 G0/3 are connected to the existing Outside switch.
- FTD1 G0/0 and FTD2 G0/0 are the Inside interfaces and connect toward the existing Inside LAN segment/switch.
- G0/1 remains the dedicated HA Failover link.
- G0/2 remains the dedicated HA Stateful link.
- Existing Management0/0-to-Cloud connections must remain unchanged.

## Proposed R6 connections

| R6 interface | Connect to | Addressing |
|---|---|---|
| G0/0 | Existing Outside switch | `192.168.1.1/24` proposed |
| G0/1 | One available EVE Cloud only if its mapping is known | TBD; DHCP/static method and gateway unknown |

The R6 G0/0 connection makes R6 a router on the same Outside segment as the FTDs. It does not, by itself, provide Internet access. External connectivity requires a working upstream interface/default route, and potentially NAT depending on the upstream network.

## EVE network menu observed by the user

The user's EVE Network menu displayed Bridge and Cloud0 through Cloud9. It did not display a NAT option. Therefore, this project does not rely on an EVE NAT network.

- Do not select Cloud0 blindly. Existing management connections use Cloud/Net nodes and must not be disturbed.
- Cloud1-Cloud9 can be considered only if the relevant Cloud is mapped to a usable upstream network in the remote EVE environment.
- Because the Cloud mappings and upstream gateway are not known, leave R6 G0/1 unconfigured until a mapping can be validated.
- If no upstream Cloud is available, the R6-to-Outside-SW portion can still be used as an isolated lab-side router, but Internet reachability will not exist.

## Safe R6 G0/0 template

This is the only interface configuration currently grounded by the proposed design. Check that `192.168.1.1` is not already in use before applying it.

```cisco
configure terminal
!
interface GigabitEthernet0/0
 description TO-EXISTING-FTD-OUTSIDE-SWITCH
 ip address 192.168.1.1 255.255.255.0
 no shutdown
!
end
```

Do not configure G0/1, a default route, or NAT yet. Those depend on the actual upstream Cloud mapping and address/gateway information.

## Suggested connection order

1. Keep all current FTD and management cables in place.
2. Connect R6 G0/0 to an unused port on the existing Outside switch.
3. Confirm the switch port is up and the `192.168.1.1` address is unused.
4. Configure and verify R6 G0/0.
5. Only then investigate an available Cloud1-Cloud9 mapping for R6 G0/1.
6. Do not use Cloud0 for the ISP uplink unless you have verified it will not interfere with management connectivity.

## Not yet implemented

- R6 G0/1 address and gateway.
- R6 default route.
- R6 NAT overload (only if the upstream design requires it).
- FTD NAT policy (separate from router NAT and only if the lab traffic design requires it).
