# 3. FMC Manual NAT – Dynamic PAT

## 3.1 Purpose

Dynamic PAT translates the source address of inside clients to the FTD outside interface address. In this lab, the translated source should be the address configured on `G0/1` (`192.168.1.2/24`). The destination address (for example, R6 Loopback0) is not translated.

The Corporate rule is the known working template. Retain it and do not edit it unnecessarily.

## 3.2 Corporate Dynamic PAT rule

NAT policy name used in FMC: `FTD1-NAT-POLICY`.

Open **Devices → NAT → FTD1-NAT-POLICY**. Add/edit a **Manual NAT Rule**.

### Basic / rule settings

| Field | Value |
|---|---|
| Rule name | `LAB-CORP-DYNAMIC-PAT` (or preserve the actual working name) |
| Rule type | Manual NAT Rule |
| Translation type | Dynamic |
| Enabled | Yes |

### Interface Objects

| Field | Value |
|---|---|
| Source Interface Objects | `CORPORATE-ZONE` |
| Destination Interface Objects | Exact Outside security zone assigned to `G0/1` |

### Translation

| Field | Value |
|---|---|
| Original Source | `CORP-VLAN10-NET` (`10.10.10.0/24`) |
| Original Destination | Blank / not specified |
| Translated Source | Destination Interface IP |
| Translated Destination | Blank / not specified |

PAT Pool: leave unconfigured when using Destination Interface IP. Advanced settings: retain the defaults for this basic lab unless there is a specific documented requirement.

**Why leave destination translation fields blank?** This is source PAT. Only the source address changes. The destination remains the R6 loopback (or any other destination matched by the ACP/routing policy).

## 3.3 Expected Corporate packet change

Example only, assuming the Corporate test PC is `10.10.10.10` and the target loopback is whatever is confirmed on R6:

| Packet stage | Source | Destination |
|---|---|---|
| Before FTD NAT | `10.10.10.10` | R6 Loopback0 (verify IP) |
| After FTD PAT | `192.168.1.2` | Same R6 Loopback0 IP |
| Reply returning to FTD | R6 Loopback0 IP | `192.168.1.2` |
| After reverse translation | R6 Loopback0 IP | `10.10.10.10` |

PAT also tracks transport/ICMP identifiers so multiple inside endpoints can share the outside address. The exact translation entry can be inspected with `show xlate` after generating traffic.

## 3.4 Guest Dynamic PAT rule

Add a separate Manual NAT Rule. Do not modify the working Corporate rule.

### Basic / rule settings

| Field | Value |
|---|---|
| Rule name | `LAB-GUEST-DYNAMIC-PAT` |
| Rule type | Manual NAT Rule |
| Translation type | Dynamic |
| Enabled | Yes |

### Interface Objects

| Field | Value |
|---|---|
| Source Interface Objects | Exact Guest security zone assigned to `G0/0.20` |
| Destination Interface Objects | Exact Outside security zone assigned to `G0/1` |

### Translation

| Field | Value |
|---|---|
| Original Source | `GUEST-VLAN20-NET` (`10.20.20.0/24`) |
| Original Destination | Blank |
| Translated Source | Destination Interface IP |
| Translated Destination | Blank |

PAT Pool: blank. Advanced: defaults for this basic lab.

Status: Guest gateway ping to `10.20.20.1` was successful. The end-to-end ping to R6 was not successful at the last recorded test, despite the user checking ACP/NAT. Therefore the Guest NAT path is **not confirmed working**.

## 3.5 Server Dynamic PAT rule

Add a separate Manual NAT Rule. Do not modify the Corporate rule.

### Basic / rule settings

| Field | Value |
|---|---|
| Rule name | `LAB-SERVER-DYNAMIC-PAT` |
| Rule type | Manual NAT Rule |
| Translation type | Dynamic |
| Enabled | Yes |

### Interface Objects

| Field | Value |
|---|---|
| Source Interface Objects | Exact Server security zone assigned to `G0/0.30` |
| Destination Interface Objects | Exact Outside security zone assigned to `G0/1` |

### Translation

| Field | Value |
|---|---|
| Original Source | `SERVER-VLAN30-NET` (`10.30.30.0/24`) |
| Original Destination | Blank |
| Translated Source | Destination Interface IP |
| Translated Destination | Blank |

PAT Pool: blank. Advanced: defaults for this basic lab.

Status: Server end-to-end NAT test has not been confirmed. Verify the Windows Server's actual IP, subnet mask, default gateway, VLAN connection, and ACP match before testing.

## 3.6 NAT rule verification checklist

For each VLAN rule, confirm:

- Rule is enabled.
- It is a Manual NAT Rule with Dynamic translation.
- Source interface object is the correct zone for that VLAN.
- Destination interface object is the exact Outside zone assigned to `G0/1`.
- Original Source is the correct network object/subnet.
- Translated Source is Destination Interface IP.
- Original Destination and Translated Destination are blank for this source PAT use case.
- PAT Pool is not populated.
- The rule is saved and included in a successful deployment.

**Important:** A NAT rule does not replace an ACP rule. The ACP must permit the flow independently.
