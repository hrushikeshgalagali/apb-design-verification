# Bounded formal result

- Executable commit: `9f5368842288b2b562464ed060136dce7966cae3`
- Run: [Advanced verification](https://github.com/hrushikeshgalagali/apb-design-verification/actions/runs/51909753338), formal job 160492056257.
- Tool: Yosys SAT, 18 sequential steps with set-assumes, initial-zero and verify options.
- Solver: 305,967 variables and 825,196 clauses. Log: `SAT proof finished - no model found: SUCCESS!`

The harness constrains an initial reset followed by legal stable setup/access transactions, with a fixed two-cycle wait. It compares response qualification, wait count, read-only ID, register reads and byte-masked writes against an independent model. It does not explore arbitrary malformed requesters, mid-transaction asynchronous reset, other wait parameters or unbounded proof. Reset/initial state restriction is explicit. No target-timing or full compliance claim. The complete job log and formal.log artifact are linked in the run.
