IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
.PHONY: test synth clean
test:
	mkdir -p build
	$(IVERILOG) -g2012 -s tb_round_robin -o build/arb rtl/round_robin_arbiter.sv tb/tb_round_robin.sv
	$(VVP) build/arb
synth:
	mkdir -p build
	$(YOSYS) -p 'read_verilog -sv rtl/round_robin_arbiter.sv; synth -top round_robin_arbiter; check; stat; write_json build/arbiter.json'
clean:
	rm -rf build
