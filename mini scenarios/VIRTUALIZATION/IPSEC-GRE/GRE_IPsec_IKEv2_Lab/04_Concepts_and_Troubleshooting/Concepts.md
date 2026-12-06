# Key Concepts

- **IKEv2 proposal:** Selects algorithms used to negotiate the IKE security association.
- **IKEv2 policy:** Associates proposals with policy selection.
- **IKEv2 keyring:** Defines peer matching and pre-shared-key information.
- **IKEv2 profile:** Matches the peer and selects authentication/keyring settings.
- **IPsec transform set:** Defines ESP encryption, integrity and mode.
- **IPsec profile:** Binds the transform set to the IKEv2 profile and is applied to Tunnel0.
- **GRE Tunnel0:** Creates a logical tunnel interface that can carry routed traffic and routing protocol packets.
- **Protocol 47:** IP protocol number for GRE. The supplied IPsec SA selectors show protocol 47.
- **OSPF over GRE:** Allows OSPF adjacency and route exchange over the logical tunnel after tunnel reachability is working.

## Recommended troubleshooting order

1. Physical interfaces and underlay IP connectivity.
2. IKEv2 SA state.
3. IPsec SA and packet counters.
4. GRE Tunnel0 state and tunnel endpoint ping.
5. OSPF neighbor and route learning.
6. End-to-end LAN host routing and any ACL/firewall policy.
