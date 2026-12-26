# Interview guide
APB is used for simple low-throughput peripherals. A setup phase selects a register; an access phase asserts PENABLE. Wait states allow a completer to defer response. A register write takes effect only on a completing access. PSTRB selects modified bytes; reads use no byte strobes.

- Why latch setup values? A clearly defined transaction boundary and easier verification of wait states.
- Why qualify PSLVERR with completion? Errors are sampled as part of the completed transfer, not while waiting.
- Why scoreboard rather than only drive waveforms? It independently predicts expected register data and checks actual outputs.
- What does synthesis establish? Logical netlist generation, not timing closure.
- How would UVM extend the test? Separate randomized transactions, driver, monitor, coverage collector and scoreboard with an analysis port.

Exercises: add a write-one-to-clear status register; add a second peripheral and address decoder; verify the reset-aborted transfer; implement protocol SVA and explore bounded formal checking.
