# Wireshark Filters and Capture Plan

## 1. Display filters

| Protocol / purpose | Wireshark display filter | What to look for |
|---|---|---|
| All OSPF packets | `ospf` | Hello, Database Description, Link-State Request/Update/Acknowledgment |
| OSPF protocol number | `ip.proto == 89` | OSPF packets on the R1–R2 and R1–R5 links |
| All EIGRP packets | `eigrp` | Hello and routing updates on the R3–R4 link |
| EIGRP protocol number | `ip.proto == 88` | EIGRP packets on the R3–R4 link |
| All BGP packets | `bgp` | OPEN, UPDATE, KEEPALIVE and NOTIFICATION messages |
| BGP TCP session | `tcp.port == 179` | BGP messages carried over TCP port 179 |
| iBGP peer link | `tcp.port == 179 && ip.addr == 10.0.23.1 && ip.addr == 10.0.23.2` | BGP exchange between R2 and R3 |
| R2–R7 eBGP | `tcp.port == 179 && (ip.addr == 10.0.27.1 || ip.addr == 10.0.27.2)` | External BGP exchange with AS 65010 |
| R3–R8 eBGP | `tcp.port == 179 && (ip.addr == 10.0.38.1 || ip.addr == 10.0.38.2)` | External BGP exchange with AS 65020 |
| One endpoint | `ip.addr == 10.0.23.1` | Packets to or from the selected router address |

Wireshark field names can vary by version. The broad protocol filters (`ospf`, `eigrp`, `bgp`) are the safest first filters. If an expression is not accepted, use the protocol filter and narrow the display through the packet details pane.

## 2. Where to capture in EVE-NG

| Link | Capture | Expected protocol |
|---|---|---|
| R1–R2 (`10.0.12.0/30`) | Start capture on the R1–R2 link | OSPF Area 0 |
| R1–R5 (`10.0.15.0/30`) | Start capture on the R1–R5 link | OSPF Area 10 |
| R3–R4 (`10.0.34.0/30`) | Start capture on the R3–R4 link | EIGRP AS 100 |
| R2–R3 (`10.0.23.0/30`) | Start capture on the R2–R3 link | iBGP over TCP/179 |
| R2–R7 (`10.0.27.0/30`) | Start capture on the R2–R7 link | eBGP over TCP/179 |
| R3–R8 (`10.0.38.0/30`) | Start capture on the R3–R8 link | eBGP over TCP/179 |

## 3. Capture exercise

1. Start a capture on the relevant link before resetting a neighbor or making a controlled route change.
2. Apply the display filter for that routing protocol.
3. Select one packet and expand the protocol section.
4. Record the source/destination addresses and the packet type.
5. For BGP UPDATE messages, inspect the advertised/withdrawn NLRI, NEXT_HOP and AS_PATH attributes where displayed.
6. Save the capture as a `.pcapng` file and record which link and stage it represents.

Do not clear or reset all routing adjacencies merely to generate traffic. Capture the normal periodic and update traffic first; use a controlled single-neighbor reset only in a disposable lab window if a fresh OPEN/UPDATE exchange is needed.
