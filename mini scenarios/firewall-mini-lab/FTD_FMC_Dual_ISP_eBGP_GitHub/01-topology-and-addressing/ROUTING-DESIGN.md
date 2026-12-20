# Routing Design: OSPF plus eBGP

## 1. Existing OSPF foundation

OSPF remains enabled while BGP is added:

- FTD: OSPF Process 1, Area 0, Router ID 10.255.255.1.
- R6: OSPF process ID 10 (local process ID), Router ID 10.255.255.6.
- R10: OSPF process ID 10 (local process ID), Router ID 10.255.255.10.
- R9: OSPF process ID 10 (local process ID), Router ID 10.255.255.9.

OSPF process IDs are locally significant; they do not need to be identical on each device. The OSPF adjacencies and OSPF ECMP zone `ECMP-WAN-PATHS` are already established from the previous lab.

## 2. Why OSPF and BGP can coexist

OSPF and BGP are separate routing protocols:

- OSPF packets use IP protocol number 89.
- BGP uses TCP port 179.

They can form separate control-plane adjacencies over the same routed interface. They do not become one protocol, and one does not automatically redistribute routes into the other.

## 3. BGP peer topology

FTD (AS 65001) has two directly connected eBGP peers:

- R6 at 192.168.1.1, remote AS 65010.
- R10 at 192.168.2.1, remote AS 65020.

R9 (AS 65030) has two directly connected eBGP peers:

- R6 at 172.16.12.1, remote AS 65010.
- R10 at 172.16.29.1, remote AS 65020.

R6 and R10 are transit eBGP speakers between the remote AS 65030 and FTD AS 65001.

## 4. Initial prefix flow

R9 originates only `198.51.100.1/32` using a BGP `network` statement. It must already exist in R9's routing table (Loopback0 is connected).

Expected AS_PATHs when FTD receives the prefix:

- Via R6: `65010 65030`
- Via R10: `65020 65030`

Both routes have two AS numbers in the AS_PATH, but the sequences are not identical.

## 5. Route preference: two separate decisions

First, BGP chooses its best path among the paths in the BGP table by evaluating BGP attributes (for example weight, local preference, AS_PATH, origin, MED and later tie-breakers).

Second, the routing table selects between protocols using administrative distance. On Cisco platforms, eBGP's default administrative distance is normally 20 and OSPF's is 110. Therefore, a valid installed eBGP route to the same prefix normally wins over the OSPF route.

Do not confuse an OSPF metric (for example 21) with BGP AS_PATH length or BGP Local Preference. They are different selection mechanisms.

## 6. BGP multipath is not OSPF ECMP

- OSPF ECMP is controlled by OSPF route costs and the FTD ECMP Traffic Zone configuration.
- BGP multipath is configured under BGP IPv4 general settings (`Number of Paths`). It has separate path-attribute eligibility requirements.

Do not assume the OSPF ECMP zone automatically enables BGP multipath. This lab initially leaves BGP Number of Paths at its default value of 1.

## 7. No mutual redistribution in the base lab

Do not configure `redistribute ospf 1` into BGP or `redistribute bgp 65001` into OSPF in the initial exercise. We only need one BGP-originated remote prefix to verify the peers and route selection.
