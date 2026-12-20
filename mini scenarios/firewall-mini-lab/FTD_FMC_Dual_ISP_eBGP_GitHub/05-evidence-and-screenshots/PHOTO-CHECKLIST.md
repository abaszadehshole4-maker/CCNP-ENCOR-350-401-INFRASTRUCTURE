# Screenshot and Evidence Checklist

Add your own screenshots to `images/`. Suggested filenames are below. The package intentionally contains placeholders only.

| # | Suggested filename | Evidence to capture |
|---:|---|---|
| 1 | `01-topology.png` | EVE-NG topology showing FTD, R6, R10 and R9 |
| 2 | `02-ip-address-plan.png` | IP address/interface worksheet |
| 3 | `03-r9-bgp-config.png` | R9 BGP running configuration |
| 4 | `04-r6-bgp-config.png` | R6 BGP configuration |
| 5 | `05-r10-bgp-config.png` | R10 BGP configuration |
| 6 | `06-r9-bgp-summary.png` | R9 BGP peers Established |
| 7 | `07-r6-bgp-summary.png` | R6 BGP peers Established |
| 8 | `08-r10-bgp-summary.png` | R10 BGP peers Established |
| 9 | `09-fmc-bgp-general.png` | FMC BGP AS 65001 and Router ID 10.255.255.1 |
| 10 | `10-fmc-bgp-neighbors.png` | FMC two IPv4 neighbors and remote AS values |
| 11 | `11-deployment-success.png` | Successful deployment to managed device FTD |
| 12 | `12-ftd-bgp-summary.png` | FTD BGP neighbor summary |
| 13 | `13-ftd-bgp-paths.png` | FTD BGP table for 198.51.100.1/32, with paths and AS_PATH |
| 14 | `14-ftd-route-selection.png` | FTD route table showing the installed BGP path |
| 15 | `15-failover-r6-withdraw.png` | Neighbor state/path while R6 BGP neighbor is shut down |
| 16 | `16-failover-r6-restore.png` | Both BGP peers restored |
| 17 | `17-optional-vlan-advertisements.png` | Optional network advertisement settings and learned prefixes |
| 18 | `18-local-preference.png` | Optional route-map Local Preference settings |

## Screenshot guidance

- Capture the entire FMC section title and relevant fields where possible.
- Hide or redact usernames, public management addresses, tokens, passwords and other sensitive values.
- Do not include passwords or pre-shared secrets in screenshots or GitHub files.
- Add a short caption under each image in the README or a separate evidence log.
