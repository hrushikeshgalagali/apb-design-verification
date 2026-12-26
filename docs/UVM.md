# Reusable UVM environment

This original educational environment uses a typed sequence item and constrained random stimulus, a sequencer, active driver, monitor, agent, environment, analysis port and reference scoreboard. The sequence contains 19 directed transfers and 300 randomized transfers. The scoreboard checks byte masks, error responses, read data, fixed two-cycle wait and required stimulus classes. No functional covergroup percentage is reported; counters report the observed categories only.

Install a recent Verilator with UVM support and an upstream Accellera UVM library. See [Accellera uvm-core](https://github.com/accellera-official/uvm-core) and [CHIPS Alliance upstream UVM support announcement](https://www.chipsalliance.org/news/uvm-verilator/). Run `make uvm UVM_HOME=/path/to/uvm-core`. The project does not vendor third-party UVM code.

The baseline non-UVM testbench remains independently executable. The UVM source and runner are new; consult the dedicated Actions run before claiming execution. Midstream reset, passive agent mode, configuration randomization and covergroups are not included in this version.
