# Multicycle RISC-V CPU (RV32I)

This project implements a multicycle 32-bit RISC-V CPU conforming to the RV32I instruction set. The processor is written in SystemVerilog and is designed to be synthesized and run on a Lattice iCE40 FPGA. The CPU has been tested and validated on a board with custom assembly code, and has proven fully functional.

## Architecture

The CPU uses a 5-stage finite state machine (fetch, decode, execute, memory, writeback) to execute instructions over multiple clock cycles. The top-level `top` module instantiates a `cpu` module, which internally includes an ALU, register file, instruction decoder, and memory module. Each component is implemented in a separate file for clarity and modularity.

The register file contains 32 general-purpose 32-bit registers (`x0–x31`), with `x0` hardwired to zero. Reads are combinational, while writes occur on the rising clock edge. The decoder parses instructions combinationally and expands immediates as required by RV32I. The ALU supports all arithmetic, logical, shift, and comparison operations needed for the ISA.

## Instruction Support

The CPU supports 37 RV32I instructions, including U-, J-, B-, R-, and I-type instructions, as well as loads and stores. All RV32I instructions are implemented except `ECALL`, `EBREAK`, and atomic instructions.

## Verification

Verification was performed using Icarus Verilog and GTKWave. The design was tested against a custom RV32I assembly program, with waveforms confirming correct register values, control flow, and memory behavior for all instruction classes.

## Hardware

The design synthesizes for an iCE40 FPGA and has been run on hardware for basic validation.
