// High level module for RISC-V CPU implementation, for the RV32I subset.
// This module integrates the register file, memory, ALU, and decoder modules. Using a FSM to manage instruction fetch, decode, execute, memory access, and write-back stages.
// Instructions fully implemented:
// - LUI, AUIPC
// - JAL, JALR
// - B-type Branch instructions (BEQ, BNE, BLT, BGE, BLTU, BGEU)
// - I-type ALU instructions (ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI)
// - Load instructions (LB, LH, LW, LBU, LHU)
// - Store instructions (SB, SH, SW)
// - R-type ALU instructions (ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND)



`include "memory.sv"
`include "register.sv"
`include "alu.sv"
`include "decoder.sv"

module cpu (
    input logic clk,
    input logic SW_RESET,
    output logic led,
    output logic red,
    output logic green,
    output logic blue
);

    // CPU internal signals go here

    logic [31:0] pc = 32'h1000;                                                     // Program Counter
    logic [31:0] next_pc = 32'h1000;                                                // Next Program Counter (after branch, jump, or +4)
    logic [31:0] temp_next_pc;                                                      // Temporary next PC value
    logic        update_next_pc;                                                    // Signal to update next_pc
    logic [31:0] instruction;                                                       // Current instruction

    logic [4:0]  rs1_addr, rs2_addr, rd_addr;                                       // Register addresses
    logic [31:0] rs1_data, rs2_data, rd_data;                                       // Register data
    logic        reg_write_enable;                                                  // Register write enable 

    logic [31:0] alu_in1, alu_in2;                                                  // ALU inputs
    logic [31:0] alu_result;                                                        // ALU result
    logic [31:0] alu_output;                                                        // Stored ALU output
    alu_op_t     alu_control;                                                        // ALU control signal

    decoded_t    decoded_instruction;                                               // Decoded instruction fields. Struct definition in decoder.sv

    logic        mem_write_enable;                                                  // Memory write enable
    logic [31:0] mem_address;                                                       // Address for memory read/write
    logic [31:0] mem_write_data;                                                    // Data to write to memory
    logic [31:0] mem_read_data;                                                     // Data read from memory
    logic [31:0] memory_data_out;                                                   // Stored memory read data

    typedef enum logic [2:0] {                                                      // FSM states
        FETCH,
        DECODE,
        EXECUTE,
        MEMORY,
        WRITEBACK
    } state_t;

    state_t current_state = FETCH, next_state;                                             // FSM states
        

    // Instantiate register module

    register regs (
        .clk(clk),
        .write_enable(reg_write_enable),
        .write_data(rd_data),
        .write_address(rd_addr),
        .read_address1(rs1_addr),
        .read_address2(rs2_addr),
        .read_data1_output(rs1_data),
        .read_data2_output(rs2_data)
    );

    // Instantiate memory module

    memory #(
        .IMEM_INIT_FILE_PREFIX("prog")
    ) mem (
        .clk(clk),
        .funct3(decoded_instruction.funct3),
        .dmem_wren(mem_write_enable),
        .dmem_address(mem_address),
        .dmem_data_in(mem_write_data),
        .imem_address(pc),
        .imem_data_out(instruction),
        .dmem_data_out(mem_read_data),
        .reset(),                               
        .led(led),
        .red(red),
        .green(green),
        .blue(blue)
    );

    // Instantiate ALU module

    ALU alu (
        .operand_a(alu_in1),
        .operand_b(alu_in2),
        .alu_control(alu_control),
        .alu_result(alu_result)
    );

    // Instantiate decoder module

    decoder dec (
        .instruction(instruction),
        .decoded(decoded_instruction)
    );

    // State machine and control logic

    always_ff @(posedge clk or posedge SW_RESET) begin
        if (SW_RESET) begin
            current_state <= FETCH;
            pc <= 32'h1000; // Reset PC to 0x1000
        end else begin
            current_state <= next_state;
            if (update_next_pc) begin
                next_pc <= temp_next_pc; // Update PC
            end

            if (current_state == FETCH) begin
                pc <= next_pc; // Update PC
            end else if (current_state == EXECUTE) begin
                alu_output <= alu_result; // Store ALU result
                mem_address <= alu_result; // Store memory address
            end else if (current_state == MEMORY) begin
                // mem_address <= alu_output; // Store memory address
            end
        end
    end


    always_comb begin
        // Default signal values
        reg_write_enable = 1'b0;
        mem_write_enable = 1'b0;
        alu_in1 = 32'b0;
        alu_in2 = 32'b0;
        alu_control = ALU_ADD; // Default to ADD
        rs1_addr = decoded_instruction.rs1;
        rs2_addr = decoded_instruction.rs2;
        rd_addr = decoded_instruction.rd;
        mem_write_data = 32'b0;
        rd_data = 32'b0;
        temp_next_pc = pc;
        update_next_pc = 1'b0;
        next_state = FETCH; // Default next state


        case (current_state)
            FETCH: begin
                // Instruction fetch is automagically handled by memory module.
                next_state = DECODE;
            end
            DECODE: begin
                // Decoding mostly handled by decoder module, but we still need to setup sometimes for next stages.
                case (decoded_instruction.opcode)
                    7'b0110111: begin // LUI
                        next_state = EXECUTE;
                    end
                    7'b0010111: begin // AUIPC
                        next_state = EXECUTE;
                    end
                    7'b1101111: begin // JAL
                        next_state = EXECUTE;
                    end
                    7'b1100111: begin // JALR
                        next_state = EXECUTE;
                    end
                    7'b1100011: begin // B-type Branch Instructions
                        next_state = EXECUTE;
                    end
                    7'b0000011: begin // Load instructions
                        next_state = EXECUTE;
                    end
                    7'b0100011: begin // S-type Store instructions
                        next_state = EXECUTE;
                    end
                    7'b0010011: begin // I-type ALU instructions
                        next_state = EXECUTE;
                    end
                    7'b0110011: begin // R-type ALU instructions
                        next_state = EXECUTE;
                    end
                    default: begin
                        temp_next_pc = pc + 4; // Default next PC to PC + 4
                        update_next_pc = 1'b1;
                        next_state = FETCH; // Default to NOP
                    end
                endcase
            end
            EXECUTE: begin
                temp_next_pc = pc + 4; // Default next PC to PC + 4
                update_next_pc = 1'b1;
                case (decoded_instruction.opcode)
                    7'b0110111: begin // LUI
                        alu_in1 = 32'b0;
                        alu_in2 = decoded_instruction.imm;
                        alu_control = ALU_ADD;
                        next_state = WRITEBACK;
                    end
                    7'b0010111: begin // AUIPC
                        alu_in1 = pc;
                        alu_in2 = decoded_instruction.imm;
                        alu_control = ALU_ADD;
                        next_state = WRITEBACK;
                    end
                    7'b1101111: begin // JAL
                        alu_in1 = pc;
                        alu_in2 = decoded_instruction.imm;
                        alu_control = ALU_ADD;
                        temp_next_pc = alu_result;
                        next_state = WRITEBACK;
                    end
                    7'b1100111: begin // JALR
                        alu_in1 = rs1_data;
                        alu_in2 = decoded_instruction.imm;
                        alu_control = ALU_ADD;
                        temp_next_pc = alu_result & ~32'b1; // Clear LSB
                        next_state = WRITEBACK;
                    end
                    7'b1100011: begin // B-type Branch instructions
                        case (decoded_instruction.funct3)
                            3'b000: begin // BEQ
                                if (rs1_data == rs2_data) begin
                                    temp_next_pc = pc + decoded_instruction.imm;
                                end
                            end
                            3'b001: begin // BNE
                                if (rs1_data != rs2_data) begin
                                    temp_next_pc = pc + decoded_instruction.imm;
                                end
                            end
                            3'b100: begin // BLT
                                if ($signed(rs1_data) < $signed(rs2_data)) begin
                                    temp_next_pc = pc + decoded_instruction.imm;
                                end 
                            end
                            3'b101: begin // BGE
                                if ($signed(rs1_data) >= $signed(rs2_data)) begin
                                    temp_next_pc = pc + decoded_instruction.imm;
                                end
                            end
                            3'b110: begin // BLTU
                                if (rs1_data < rs2_data) begin
                                    temp_next_pc = pc + decoded_instruction.imm;
                                end
                            end
                            3'b111: begin // BGEU
                                if (rs1_data >= rs2_data) begin
                                    temp_next_pc = pc + decoded_instruction.imm;
                                end
                            end
                        endcase
                        next_state = FETCH;
                    end
                    7'b0000011: begin // Load instructions (I-type), (LB, LH, LW, LBU, LHU)
                        alu_in1 = rs1_data;
                        alu_in2 = decoded_instruction.imm;
                        alu_control = ALU_ADD; // Calculate effective address
                        next_state = MEMORY;
                    end
                    7'b0100011: begin // S-type Store instructions
                        alu_in1 = rs1_data;
                        alu_in2 = decoded_instruction.imm;
                        alu_control = ALU_ADD; // Calculate effective address
                        next_state = MEMORY;
                    end

                    7'b0010011: begin // I-type ALU instructions
                        alu_in1 = rs1_data;
                        alu_in2 = decoded_instruction.imm;
                        case (decoded_instruction.funct3)
                            3'b000: alu_control = ALU_ADD; // ADDI
                            3'b010: alu_control = ALU_SLT; // SLTI
                            3'b011: alu_control = ALU_SLTU; // SLTIU
                            3'b100: alu_control = ALU_XOR; // XORI
                            3'b110: alu_control = ALU_OR;  // ORI
                            3'b111: alu_control = ALU_AND; // ANDI
                            3'b001: alu_control = ALU_SLL; // SLLI
                            3'b101: begin
                                case (decoded_instruction.funct7)
                                    7'b0000000: alu_control = ALU_SRL; // SRLI
                                    7'b0100000: alu_control = ALU_SRA; // SRAI
                                    default: alu_control = ALU_ADD; // Default to ADD for other funct7
                                endcase
                            end 
                            default: alu_control = ALU_ADD; // Default to ADD for other R-type ops
                        endcase
                        next_state = WRITEBACK;
                    end
                    7'b0110011: begin // R-type ALU instructions
                        alu_in1 = rs1_data;
                        alu_in2 = rs2_data;
                        case (decoded_instruction.funct3)
                            3'b000: begin
                                case (decoded_instruction.funct7)
                                    7'b0000000: alu_control = ALU_ADD; // ADD
                                    7'b0100000: alu_control = ALU_SUB; // SUB
                                    default: alu_control = ALU_ADD; // Default to ADD for other funct7
                                endcase
                            end
                            3'b001: alu_control = ALU_SLL; // SLL
                            3'b010: alu_control = ALU_SLT; // SLT
                            3'b011: alu_control = ALU_SLTU; // SLTU
                            3'b100: alu_control = ALU_XOR; // XOR
                            3'b101: begin
                                case (decoded_instruction.funct7)
                                    7'b0000000: alu_control = ALU_SRL; // SRL
                                    7'b0100000: alu_control = ALU_SRA; // SRA
                                    default: alu_control = ALU_ADD; // Default to ADD for other funct7
                                endcase
                            end 
                            3'b110: alu_control = ALU_OR;  // OR
                            3'b111: alu_control = ALU_AND; // AND
                            default: alu_control = ALU_ADD; // Default to ADD for other R-type ops
                        endcase
                        next_state = WRITEBACK;
                    end
                    default: next_state = FETCH;
                endcase
            end
            MEMORY: begin
                case (decoded_instruction.opcode)
                    7'b0000011: begin // Load instructions
                        next_state = WRITEBACK;
                    end
                    7'b0100011: begin // Store instructions
                        mem_write_data = rs2_data;
                        mem_write_enable = 1'b1;
                        next_state = FETCH;
                    end
                    default: next_state = FETCH;
                endcase
            end
            WRITEBACK: begin
                case (decoded_instruction.opcode)
                    7'b0110111: begin // LUI
                        rd_data = decoded_instruction.imm;
                        reg_write_enable = 1'b1;
                    end
                    7'b0010111: begin // AUIPC
                        rd_data = alu_output;
                        reg_write_enable = 1'b1;
                    end
                    7'b1101111: begin // JAL
                        rd_data = pc + 4;
                        reg_write_enable = 1'b1;
                    end
                    7'b1100111: begin // JALR
                        rd_data = pc + 4;
                        reg_write_enable = 1'b1;
                    end
                    7'b0000011: begin // Load instructions
                        case (decoded_instruction.funct3)
                            3'b000: begin // LB
                                rd_data = {{24{mem_read_data[7]}}, mem_read_data[7:0]};
                            end
                            3'b001: begin // LH
                                rd_data = {{16{mem_read_data[15]}}, mem_read_data[15:0]};
                            end
                            3'b010: begin // LW
                                rd_data = mem_read_data;
                            end
                            3'b100: begin // LBU
                                rd_data = {24'b0, mem_read_data[7:0]};
                            end
                            3'b101: begin // LHU
                                rd_data = {16'b0, mem_read_data[15:0]};
                            end
                            default: rd_data = mem_read_data; // Default to full word load
                        endcase
                        reg_write_enable = 1'b1;
                    end
                    7'b0010011: begin // I-type ALU instructions
                        rd_data = alu_output;
                        reg_write_enable = 1'b1;
                    end
                    7'b0110011: begin // R-type ALU instructions
                        rd_data = alu_output;
                        reg_write_enable = 1'b1;
                    end
                endcase
            next_state = FETCH;
            end
            default: next_state = FETCH;
        endcase
    end
endmodule