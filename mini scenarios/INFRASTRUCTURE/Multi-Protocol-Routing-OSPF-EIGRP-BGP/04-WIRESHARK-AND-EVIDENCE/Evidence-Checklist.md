# Evidence Checklist for GitHub

Add your own screenshots and packet captures to this folder after completing the lab. The repository includes an `evidence/` directory as a placeholder.

## Recommended screenshots

- [ ] Full EVE topology with router names and protocol domains visible.
- [ ] R1 `show ip ospf neighbor` showing the Area 0 and Area 10 adjacencies.
- [ ] R1 `show ip ospf interface brief` showing its ABR area membership.
- [ ] R2 `show ip route ospf` showing the campus prefix.
- [ ] R3 `show ip eigrp neighbors` showing R4.
- [ ] R3 `show ip eigrp topology` showing the branch prefix.
- [ ] R2 and R3 `show ip bgp summary` showing all BGP sessions established.
- [ ] R2/R3 BGP entries for both external prefixes and both enterprise LANs.
- [ ] R5 and R4 routing tables showing routes learned from the other domain.
- [ ] Successful VPC-to-VPC and VPC-to-external-loopback ping tests.
- [ ] One Wireshark screenshot each for OSPF, EIGRP and BGP.

## Suggested evidence filenames

```text
EVE-Topology.png
R1-OSPF-Neighbors.png
R2-OSPF-Routes.png
R3-EIGRP-Neighbors.png
R3-EIGRP-Topology.png
R2-BGP-Summary.png
R3-BGP-Summary.png
End-to-End-Ping-Tests.png
Wireshark-OSPF.png
Wireshark-EIGRP.png
Wireshark-BGP-iBGP.png
Wireshark-BGP-eBGP.png
```

## Suggested packet-capture filenames

```text
OSPF-R1-R2-Area0.pcapng
OSPF-R1-R5-Area10.pcapng
EIGRP-R3-R4-AS100.pcapng
BGP-R2-R3-iBGP.pcapng
BGP-R2-R7-eBGP-AS65010.pcapng
BGP-R3-R8-eBGP-AS65020.pcapng
```

For each screenshot or capture, include a one- or two-sentence note explaining what it proves. Avoid uploading files that contain unrelated lab traffic or credentials.
