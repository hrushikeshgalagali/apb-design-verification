# Reusable UVM environment

This original educational environment uses a typed sequence item and constrained random stimulus, a sequencer, active driver, monitor, agent, environment, analysis port and reference scoreboard. The sequence contains 19 directed transfers and 300 randomized transfers. The scoreboard checks byte masks, error responses, read data, fixed two-cycle wait and required stimulus classes. No functional covergroup percentage is reported; counters report the observed categories only.

Install a recent Verilator with UVM support and an upstream Accellera UVM library. See [Accellera uvm-core](https://github.com/accellera-official/uvm-core) and [CHIPS Alliance upstream UVM support announcement](https://www.chipsalliance.org/news/uvm-verilator/). Run `make uvm UVM_HOME=/path/to/uvm-core`. The project does not vendor third-party UVM code.

The baseline non-UVM testbench remains independently executable. The UVM source and runner are new; consult the dedicated Actions run before claiming execution. Midstream reset, passive agent mode, configuration randomization and covergroups are not included in this version.

## Executed tool status

Accellera UVM 2020.3.1 and Verilator 5.044 compiled and linked the UVM testbench. The simulation then failed during initialization: `Input combinational region did not converge after 100 tries`. [Diagnostic run](https://github.com/hrushikeshgalagali/apb-design-verification/actions/runs/51911293759) retains the runtime log; [a retry with delayed UVM startup](https://github.com/hrushikeshgalagali/apb-design-verification/actions/runs/51912519617) reproduced the failure. No UVM transaction count, coverage or pass is claimed. The bounded formal and independent baseline simulation are separately verified. Next investigation: isolate the convergence issue in a minimal upstream UVM test or try a demonstrably compatible simulator before changing transaction logic. 
