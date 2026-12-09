SHELL := /bin/bash
IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
BUILD := build
RTL := rtl/arithmetic/quant_mac.sv
TB := tb/tb_quant_mac.sv
.PHONY: sim synth lint clean
$(BUILD):
	mkdir -p $(BUILD)
sim: | $(BUILD)
	$(IVERILOG) -g2012 -Wall -s tb_quant_mac -o $(BUILD)/tb_quant_mac $(RTL) $(TB)
	$(VVP) $(BUILD)/tb_quant_mac
lint:
	$(YOSYS) -Q -p "read_verilog -sv $(RTL); hierarchy -check -top quant_mac; proc; check"
synth: | $(BUILD)
	$(YOSYS) -Q -p "read_verilog -sv $(RTL); hierarchy -check -top quant_mac; synth -top quant_mac; stat" | tee $(BUILD)/yosys_synth.log
clean:
	rm -rf $(BUILD)
