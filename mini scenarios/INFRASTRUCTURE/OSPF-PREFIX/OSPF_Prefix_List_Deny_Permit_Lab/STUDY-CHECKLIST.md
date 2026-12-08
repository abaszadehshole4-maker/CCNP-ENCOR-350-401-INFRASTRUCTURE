# Lab checklist

- [ ] Create R1, R2, R3 and connect the links.
- [ ] Confirm interface names on each router.
- [ ] Configure R1.
- [ ] Configure R2.
- [ ] Configure R3 without the prefix-list.
- [ ] Confirm OSPF neighbors reach FULL.
- [ ] Confirm R3 learns 10.10.10.0/24 and 10.20.20.0/24.
- [ ] Save baseline command output.
- [ ] Create the ordered DENY/PERMIT prefix-list on R3.
- [ ] Apply `distribute-list prefix R3-OSPF-IN in` under OSPF on R3.
- [ ] Confirm 10.10.10.0/24 is absent from R3's route table.
- [ ] Confirm 10.20.20.0/24 remains.
- [ ] Confirm the relevant LSA is still in the OSPF database.
- [ ] Complete Exercises A, B and C.
- [ ] Remove the filter and verify routes return.
- [ ] Save screenshots and command outputs for GitHub.
