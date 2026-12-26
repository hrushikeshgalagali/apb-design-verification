.PHONY: sim synth
sim:
	@set -e; for wait in 0 2 4; do \
		iverilog -g2012 -s tb_apb -Ptb_apb.WAIT_CYCLES=$$wait -o apb.out rtl/apb_regs.sv tb/tb_apb.sv; \
		for seed in 17 42 2026; do vvp apb.out +seed=$$seed; done; \
	done
synth:
	yosys -Q -T -p 'read_verilog -sv rtl/apb_regs.sv; hierarchy -check -top apb_regs; synth -top apb_regs; check -assert; stat'
