filename = top
pcf_file = iceBlinkPico.pcf
RISCV_PREFIX = riscv32-elf
testbench = mp4_tb.sv


build:
	python split_memhfile.py prog.txt
	yosys -p "synth_ice40 -top top -json $(filename).json" $(filename).sv
	nextpnr-ice40 --up5k --package sg48 --json $(filename).json --pcf $(pcf_file) --asc $(filename).asc
	icepack $(filename).asc $(filename).bin

txt: prog.txt
	python split_memhfile.py prog.txt

prog: #for sram
	dfu-util --device 1d50:6146 --alt 0 -D $(filename).bin -R

test:
	iverilog -g2012 -o test_bench.out $(testbench)
	vvp test_bench.out
	gtkwave mp4.vcd &

clean:
	rm -rf $(filename).blif $(filename).asc $(filename).json $(filename).bin *.o *.mem *.out mp4.vcd prog0.txt prog1.txt prog2.txt prog3.txt
