# References

Official Cisco documentation used to check the FMC/FTD 7.3 procedures. Always confirm exact menu labels on the installed maintenance release because FMC interface wording can vary slightly.

1. **Cisco Secure Firewall Management Center Device Configuration Guide, 7.3 – ECMP**  
   https://www.cisco.com/c/en/us/td/docs/security/secure-firewall/management-center/device-config/730/management-center-device-config-73/routing-ecmp.html  
   Covers ECMP purpose, limits, routed-interface requirements, Global/user-defined virtual routers, creating and modifying ECMP zones, and deployment. The 7.3 guide says an interface can belong to only one ECMP zone and that a traffic zone can group up to eight interfaces.

2. **Cisco Secure Firewall Management Center Device Configuration Guide, 7.3 – OSPF**  
   https://www.cisco.com/c/en/us/td/docs/security/secure-firewall/management-center/device-config/730/management-center-device-config-73/routing-ospf.html  
   Covers OSPF process/area configuration and redistribution of connected routes into OSPF. Connected routes are external to the OSPF domain; the Optional Subnets setting allows subnet routes to be included.

3. **Cisco Secure Firewall Management Center Device Configuration Guide, 7.3 – Object Management**  
   https://www.cisco.com/c/en/us/td/docs/security/secure-firewall/management-center/device-config/730/management-center-device-config-73/objects-object-mgmt.html  
   Covers IPv4 Prefix Lists and Route Map objects, including sequence, Allow/Block action and Match Clauses.

4. **Cisco Secure Firewall Management Center Device Configuration Guide, 7.3 – Static and Default Routes**  
   https://www.cisco.com/c/en/us/td/docs/security/secure-firewall/management-center/device-config/730/management-center-device-config-73/routing-static.html  
   Describes ECMP across multiple interfaces using traffic zones and load distribution across equal-cost static or dynamic routes.

5. **Cisco Secure Firewall Management Center Device Configuration Guide, 7.3 – Policy-Based Routing**  
   https://www.cisco.com/c/en/us/td/docs/security/secure-firewall/management-center/device-config/730/management-center-device-config-73/routing-policy-based.pdf  
   Includes guidance that ECMP member interfaces should apply the same access-policy rules, and explains flow steering and interface considerations. PBR is a separate lab topic, not part of this repository's OSPF/ECMP exercise.

## Source note

The topology/IP values and reported lab outputs in this repository come from the lab operator's statements in the working conversation. Cisco references support product behaviour and navigation; they do not independently verify the operator's running configuration.
