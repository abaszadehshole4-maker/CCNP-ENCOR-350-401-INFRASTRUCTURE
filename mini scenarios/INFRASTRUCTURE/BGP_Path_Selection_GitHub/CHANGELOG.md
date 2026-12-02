# Package notes

## Consolidated GitHub edition

- Reorganized the explanations into short, ordered documentation files.
- Clarified the primary objective: compare multiple BGP paths to one prefix and influence best-path selection.
- Explained the difference between the BGP table and the IP routing table, including the author's observed R1 result.
- Corrected the Experiment 3 soft-reset direction: refresh R3 outbound on R3, or R1 inbound on R1.
- Added an explicit ISP3 MED value to avoid an unset/default MED unexpectedly winning when `bgp always-compare-med` is enabled.
- Added the required prefix-list definitions to the routers that use the experiment route-maps.
- Added final route-map permit sequences so non-target prefixes are not unintentionally denied.
- Added a customer-originated test prefix on R1 for the outbound-filtering experiment.
- Clarified that the lab is only partially runtime-verified until actual `show ip bgp summary` and `show ip bgp 203.0.113.0` outputs are saved.
- Preserved the original base router configurations and EVE-NG topology files.
