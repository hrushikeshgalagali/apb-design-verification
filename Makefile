.PHONY: sim synth
sim:
	@set -e; for wait in 0 2 4; do \
		iverilog -g2012 -s tb_apb -Ptb_apb.WAIT_CYCLES=$$wait -o apb.out rtl/apb_regs.sv tb/tb_apb.sv; \
		for seed in 17 42 2026; do vvp apb.out +seed=$$seed; done; \
	done
synth:
	yosys -Q -T -p 'read_verilog -sv rtl/apb_regs.sv; hierarchy -check -top apb_regs; synth -top apb_regs; check -assert; stat'

.PHONY: formal uvm
formal:
	yosys -Q -T -p 'read_verilog -formal -sv rtl/apb_regs.sv formal/apb_formal.sv; prep -top apb_formal -flatten; async2sync; dffunmap; memory_map; opt; sat -seq 18 -set-assumes -prove-asserts -verify -set-init-zero'
# UVM_HOME must point to the root of a simulator-compatible Accellera UVM library.
uvm:
	@test -n "$(UVM_HOME)" || (echo "Set UVM_HOME to the upstream Accellera UVM root"; exit 2)
	verilator --binary --timing --assert -Wno-fatal -j 2 --top-module tb_uvm +incdir+$(UVM_HOME)/src +define+UVM_NO_DPI $(UVM_HOME)/src/uvm_pkg.sv rtl/apb_regs.sv uvm/apb_if.sv uvm/apb_pkg.sv uvm/tb_uvm.sv
	@status=0; ./obj_dir/Vtb_uvm +UVM_TESTNAME=apb_test +verilator+seed+2026 > uvm.log 2>&1 || status=$$?; cat uvm.log; exit $$status
	grep -q 'APB UVM PASS count=319' uvm.log
	grep -Eq 'UVM_ERROR[[:space:]]*:[[:space:]]*0$$' uvm.log
	grep -Eq 'UVM_FATAL[[:space:]]*:[[:space:]]*0$$' uvm.log
