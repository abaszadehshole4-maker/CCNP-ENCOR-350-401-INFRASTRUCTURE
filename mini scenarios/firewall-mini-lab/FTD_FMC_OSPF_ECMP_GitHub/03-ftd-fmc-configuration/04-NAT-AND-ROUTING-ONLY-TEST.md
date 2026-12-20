# NAT precautions and an optional routing-only test

## What the lab previously had

The three Manual Dynamic PAT rules were reported as:

| Source object/network | Translated source |
|---|---|
| `CORP-VLAN10-NET` – `10.10.10.0/24` | Destination Interface IP (FTD outside IP `192.168.1.2`) |
| `GUEST-VLAN20-NET` – `10.20.20.0/24` | Destination Interface IP (FTD outside IP `192.168.1.2`) |
| Server object – `10.30.30.0/24` | Destination Interface IP (FTD outside IP `192.168.1.2`) |

The Corporate Dynamic PAT rule had `translate_hits = 41` in one observed output, and `show xlate` displayed ICMP PAT from `10.10.10.10` to `192.168.1.2`. Guest and Server rule counters were 0 at that point. This means Corporate PAT was observed operating; Guest and Server were not proven to be matching.

## Safe procedure for temporarily disabling PAT

Do not delete the NAT policy or NAT rules.

1. First verify OSPF return routes for all internal VLANs on R6, R10 and R9.
2. In FMC, navigate to **Devices > NAT** and edit `FTD1-NAT-POLICY`.
3. Identify the three specific Dynamic PAT rules by original source object. Do not identify rules by description alone because some descriptions in the captured output were truncated/mis-entered.
4. Use the rule's state control / right-click **State > Disable** for the three intended PAT rules.
5. Save and deploy to FTD.
6. Verify that the running NAT rules are inactive and inspect the route path.
7. Test only after the return routes are proven.
8. Restore the rules by enabling them again, save and deploy.

## Why verify routes before disabling PAT?

Without PAT, R9 must know how to reach the original source subnets, not merely the FTD outside address. The expected return routes are:

- `10.10.10.0/24`
- `10.20.20.0/24`
- `10.30.30.0/24`

These should be learned through OSPF from FTD's connected-route redistribution. Preserve the old R6 Corporate static route until the OSPF replacement has been independently verified.

## Do not assume one PAT mapping works for both ISPs

The historical PAT translation was to `192.168.1.2`, the FTD G0/1 address. This is not automatically equivalent to translating over G0/2/ISP2. If using PAT across both egresses, review the NAT rule's interface objects and the translated address strategy. Do not assume the G0/1 translation is valid through the G0/2 path.
