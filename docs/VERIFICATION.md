# Verification plan
| Requirement | Test |
|---|---|
| Setup before Access; response only at completion | Immediate checks for PREADY/PSLVERR qualification and requester stability |
| 0, 2, 4 wait cycles | Exact wait count across 3 seeds each |
| Read/write register contents | Independent scoreboard with byte-level masking |
| Read-only ID and decode error | Directed negative accesses and random addresses |
| Reset contents | Reads before traffic and after reset |
| Back-to-back transfers | PSEL remains high between successive setup phases |
| Functional stimulus coverage | Counters for reads, writes, invalid accesses, partial strobes and ID reads |
| Synthesizability | Generic Yosys synthesis and structural check |

A VCD is produced by actual simulation. No formal proof, coverage percentage, target timing or full UVM execution claim.
