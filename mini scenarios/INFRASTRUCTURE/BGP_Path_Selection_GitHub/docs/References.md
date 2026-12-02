# References

These Cisco references support command syntax and BGP soft-reset behaviour. The topology, addressing, experiment design, and user-provided routing-table evidence are based on the supplied lab archive and lab output.

1. **Cisco IOS BGP Command Reference — `set origin`:** Cisco IOS syntax is `set origin {igp | egp autonomous-system-number | incomplete}`. The ISP2 example therefore uses `set origin egp 65020`.  
   https://www.cisco.com/c/en/us/td/docs/ios-xml/ios/iproute_bgp/command/irg-cr-book/bgp-n1.html
2. **Cisco IOS BGP Command Reference — `clear ip bgp`:** explains inbound/outbound soft resets and the `clear ip bgp` command.  
   https://www.cisco.com/c/en/us/td/docs/ios-xml/ios/iproute_bgp/command/irg-cr-book/bgp-c1.html
3. **Cisco IOS XE IP Routing Configuration Guide — BGP soft configuration:** explains stored inbound updates, memory considerations, and dynamic inbound Route Refresh.  
   https://www.cisco.com/c/en/us/td/docs/routers/ios-xe/ip-routing/b-ip-routing/m_irg-soft-config.html
4. **Cisco IOS XE IP Routing Configuration Guide — route-map commands:** includes the `set origin` syntax summary.  
   https://www.cisco.com/c/en/us/td/docs/routers/ios-xe/ip-routing/b-ip-routing/m_iri-iprouting.html

Confirm command availability against the exact IOSv image and release used by the EVE-NG nodes. IOS output and some optional features can vary by version.
